const crypto = require('crypto');
const http = require('http');
const { execFile } = require('child_process');

const DB_HOST = process.env.DB_HOST || 'mysql';
const DB_PORT = process.env.DB_PORT || '3306';
const DB_USER = process.env.DB_USER || 'arcturus_user';
const DB_PASSWORD = process.env.DB_PASSWORD || 'arcturus_pw';
const DB_NAME = process.env.DB_NAME || 'arcturus';
const PORT = Number(process.env.CMS_API_PORT || 3002);

const DEFAULT_LOOK = 'hr-115-42.hd-195-19.ch-3030-82.lg-275-1408.fa-1201.ca-1804-64';
const USERNAME_PATTERN = /^[a-zA-Z0-9._=-]{3,25}$/;

const mysql = (sql) => new Promise((resolve, reject) =>
{
    const args = [
        `-h${ DB_HOST }`,
        `-P${ DB_PORT }`,
        `-u${ DB_USER }`,
        `-p${ DB_PASSWORD }`,
        '--batch',
        '--raw',
        '--skip-column-names',
        DB_NAME,
        '-e',
        sql
    ];

    execFile('mariadb', args, { maxBuffer: 1024 * 1024 }, (error, stdout, stderr) =>
    {
        if(error)
        {
            error.message = `${ error.message }\n${ stderr }`;
            reject(error);
            return;
        }

        resolve(stdout.trim());
    });
});

const sqlString = (value) => `'${ String(value).replace(/\\/g, '\\\\').replace(/'/g, "''") }'`;

const parseRows = (output) =>
{
    if(!output) return [];

    return output.split('\n').filter(Boolean).map(line => line.split('\t'));
};

const hashPassword = (password, salt = crypto.randomBytes(16).toString('hex')) =>
{
    const hash = crypto.pbkdf2Sync(password, salt, 120000, 32, 'sha256').toString('hex');

    return `${ salt }:${ hash }`;
};

const verifyPassword = (password, storedHash) =>
{
    const [ salt, hash ] = String(storedHash || '').split(':');

    if(!salt || !hash) return false;

    const candidate = hashPassword(password, salt).split(':')[1];

    return crypto.timingSafeEqual(Buffer.from(hash, 'hex'), Buffer.from(candidate, 'hex'));
};

const generateSsoTicket = () => `cms-${ Date.now() }-${ crypto.randomBytes(24).toString('hex') }`;

const initDatabase = async () =>
{
    await mysql(`
        CREATE TABLE IF NOT EXISTS cms_users (
            user_id INT NOT NULL,
            email VARCHAR(500) NOT NULL,
            password_hash VARCHAR(255) NOT NULL,
            created_at INT NOT NULL,
            updated_at INT NOT NULL,
            PRIMARY KEY (user_id),
            UNIQUE KEY email (email),
            CONSTRAINT cms_users_user_fk FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
    `);
};

const json = (response, status, data) =>
{
    const body = JSON.stringify(data);

    response.writeHead(status, {
        'Access-Control-Allow-Headers': 'Content-Type',
        'Access-Control-Allow-Methods': 'POST, OPTIONS',
        'Access-Control-Allow-Origin': '*',
        'Content-Length': Buffer.byteLength(body),
        'Content-Type': 'application/json'
    });
    response.end(body);
};

const readBody = (request) => new Promise((resolve, reject) =>
{
    let body = '';

    request.on('data', chunk =>
    {
        body += chunk;

        if(body.length > 16 * 1024)
        {
            request.destroy();
            reject(new Error('Payload muito grande.'));
        }
    });
    request.on('end', () =>
    {
        try
        {
            resolve(body ? JSON.parse(body) : {});
        }
        catch
        {
            reject(new Error('JSON inválido.'));
        }
    });
});

const publicUser = ([ id, username, email, authTicket ]) => ({
    id: Number(id),
    username,
    email,
    ssoTicket: authTicket
});

const getSessionRows = async ({ id, ssoTicket }) =>
{
    const userId = Number(id);
    const ticket = String(ssoTicket || '');

    if(!userId || !ticket) throw new Error('Sua sessão expirou. Entre novamente.');

    const rows = parseRows(await mysql(`
        SELECT users.id, users.username, cms_users.email, users.auth_ticket, cms_users.password_hash
        FROM users
        INNER JOIN cms_users ON cms_users.user_id = users.id
        WHERE users.id = ${ userId }
            AND users.auth_ticket = ${ sqlString(ticket) }
        LIMIT 1;
    `));

    if(!rows.length) throw new Error('Sua sessão expirou. Entre novamente.');

    return rows;
};

const register = async ({ username, email, password }, ip) =>
{
    const cleanUsername = String(username || '').trim();
    const cleanEmail = String(email || '').trim().toLowerCase();

    if(!USERNAME_PATTERN.test(cleanUsername)) throw new Error('Use 3 a 25 caracteres: letras, números, ponto, _, = ou -.');
    if(!cleanEmail.includes('@') || cleanEmail.length > 500) throw new Error('Informe um e-mail válido.');
    if(String(password || '').length < 4) throw new Error('Use uma senha com pelo menos 4 caracteres.');

    const existing = parseRows(await mysql(`
        SELECT users.username, cms_users.email
        FROM users
        LEFT JOIN cms_users ON cms_users.user_id = users.id
        WHERE LOWER(users.username) = LOWER(${ sqlString(cleanUsername) })
            OR LOWER(cms_users.email) = LOWER(${ sqlString(cleanEmail) })
        LIMIT 1;
    `));

    if(existing.length)
    {
        if(existing[0][0].toLowerCase() === cleanUsername.toLowerCase()) throw new Error('Esse usuário já existe.');

        throw new Error('Esse e-mail já está em uso.');
    }

    const now = Math.floor(Date.now() / 1000);
    const passwordHash = hashPassword(password);
    const ssoTicket = generateSsoTicket();
    const machineId = crypto.createHash('sha256').update(`${ cleanUsername }:${ now }`).digest('hex');

    await mysql(`
        START TRANSACTION;
        INSERT INTO users
            (username, real_name, password, mail, mail_verified, account_created, account_day_of_birth, last_login, last_online, motto, look, gender, rank, credits, pixels, points, online, auth_ticket, ip_register, ip_current, machine_id, home_room)
        VALUES
            (${ sqlString(cleanUsername) }, ${ sqlString(cleanUsername) }, '', ${ sqlString(cleanEmail) }, '1', ${ now }, 1, ${ now }, ${ now }, ${ sqlString(cleanUsername) }, ${ sqlString(DEFAULT_LOOK) }, 'M', 1, 2500, 500, 10, '0', ${ sqlString(ssoTicket) }, ${ sqlString(ip) }, ${ sqlString(ip) }, ${ sqlString(machineId) }, 0);
        SET @cms_user_id = LAST_INSERT_ID();
        INSERT INTO cms_users (user_id, email, password_hash, created_at, updated_at)
            VALUES (@cms_user_id, ${ sqlString(cleanEmail) }, ${ sqlString(passwordHash) }, ${ now }, ${ now });
        INSERT IGNORE INTO users_currency (user_id, type, amount) VALUES (@cms_user_id, 0, 5);
        INSERT IGNORE INTO users_settings (user_id) VALUES (@cms_user_id);
        COMMIT;
    `);

    const rows = parseRows(await mysql(`
        SELECT users.id, users.username, cms_users.email, users.auth_ticket
        FROM users
        INNER JOIN cms_users ON cms_users.user_id = users.id
        WHERE users.username = ${ sqlString(cleanUsername) }
        LIMIT 1;
    `));

    return publicUser(rows[0]);
};

const login = async ({ username, password }, ip) =>
{
    const cleanUsername = String(username || '').trim();

    if(!cleanUsername || !password) throw new Error('Informe usuário e senha.');

    const rows = parseRows(await mysql(`
        SELECT users.id, users.username, cms_users.email, users.auth_ticket, cms_users.password_hash
        FROM users
        INNER JOIN cms_users ON cms_users.user_id = users.id
        WHERE LOWER(users.username) = LOWER(${ sqlString(cleanUsername) })
        LIMIT 1;
    `));

    if(!rows.length || !verifyPassword(password, rows[0][4])) throw new Error('Usuário ou senha inválidos.');

    const userId = Number(rows[0][0]);
    const ssoTicket = generateSsoTicket();
    const now = Math.floor(Date.now() / 1000);

    await mysql(`
        UPDATE users
        SET auth_ticket = ${ sqlString(ssoTicket) }, last_login = ${ now }, ip_current = ${ sqlString(ip) }
        WHERE id = ${ userId }
        LIMIT 1;
    `);

    return publicUser([ rows[0][0], rows[0][1], rows[0][2], ssoTicket ]);
};

const refreshSession = async ({ id, ssoTicket }, ip) =>
{
    const rows = await getSessionRows({ id, ssoTicket });
    const userId = Number(rows[0][0]);

    const nextTicket = generateSsoTicket();
    const now = Math.floor(Date.now() / 1000);

    await mysql(`
        UPDATE users
        SET auth_ticket = ${ sqlString(nextTicket) }, last_login = ${ now }, ip_current = ${ sqlString(ip) }
        WHERE id = ${ userId }
        LIMIT 1;
    `);

    return publicUser([ rows[0][0], rows[0][1], rows[0][2], nextTicket ]);
};

const updateSettings = async ({ id, ssoTicket, email, currentPassword, newPassword }) =>
{
    const rows = await getSessionRows({ id, ssoTicket });

    if(!verifyPassword(currentPassword, rows[0][4])) throw new Error('Senha atual inválida.');

    const userId = Number(rows[0][0]);
    const cleanEmail = String(email || '').trim().toLowerCase();
    const cleanNewPassword = String(newPassword || '');
    const updates = [];

    if(!cleanEmail.includes('@') || cleanEmail.length > 500) throw new Error('Informe um e-mail válido.');

    const existingEmail = parseRows(await mysql(`
        SELECT user_id
        FROM cms_users
        WHERE LOWER(email) = LOWER(${ sqlString(cleanEmail) })
            AND user_id != ${ userId }
        LIMIT 1;
    `));

    if(existingEmail.length) throw new Error('Esse e-mail já está em uso.');

    updates.push(`email = ${ sqlString(cleanEmail) }`);
    updates.push(`updated_at = ${ Math.floor(Date.now() / 1000) }`);

    if(cleanNewPassword)
    {
        if(cleanNewPassword.length < 4) throw new Error('Use uma nova senha com pelo menos 4 caracteres.');

        updates.push(`password_hash = ${ sqlString(hashPassword(cleanNewPassword)) }`);
    }

    await mysql(`
        START TRANSACTION;
        UPDATE cms_users
        SET ${ updates.join(', ') }
        WHERE user_id = ${ userId }
        LIMIT 1;
        UPDATE users
        SET mail = ${ sqlString(cleanEmail) }
        WHERE id = ${ userId }
        LIMIT 1;
        COMMIT;
    `);

    return publicUser([ rows[0][0], rows[0][1], cleanEmail, rows[0][3] ]);
};

const deleteAccount = async ({ id, ssoTicket, currentPassword }) =>
{
    const rows = await getSessionRows({ id, ssoTicket });

    if(!verifyPassword(currentPassword, rows[0][4])) throw new Error('Senha atual inválida.');

    const userId = Number(rows[0][0]);

    await mysql(`
        START TRANSACTION;
        DELETE FROM cms_users WHERE user_id = ${ userId } LIMIT 1;
        DELETE FROM users_currency WHERE user_id = ${ userId };
        DELETE FROM users_settings WHERE user_id = ${ userId } LIMIT 1;
        DELETE FROM user_window_settings WHERE user_id = ${ userId } LIMIT 1;
        DELETE FROM users WHERE id = ${ userId } LIMIT 1;
        COMMIT;
    `);

    return { deleted: true };
};

const server = http.createServer(async (request, response) =>
{
    if(request.method === 'OPTIONS')
    {
        json(response, 204, {});
        return;
    }

    if(request.method !== 'POST' || ![ '/api/login', '/api/register', '/api/session', '/api/settings', '/api/delete-account' ].includes(request.url))
    {
        json(response, 404, { message: 'Rota não encontrada.' });
        return;
    }

    try
    {
        const body = await readBody(request);
        const ip = (request.headers['x-forwarded-for'] || request.socket.remoteAddress || '127.0.0.1').toString().split(',')[0].trim();

        if(request.url === '/api/delete-account')
        {
            json(response, 200, await deleteAccount(body));
            return;
        }

        const user = request.url === '/api/register' ? await register(body, ip) : (request.url === '/api/session' ? await refreshSession(body, ip) : (request.url === '/api/settings' ? await updateSettings(body) : await login(body, ip)));

        json(response, 200, { user });
    }
    catch(error)
    {
        const message = error && error.message ? error.message.split('\n')[0] : 'Erro inesperado.';

        json(response, 400, { message });
    }
});

initDatabase()
    .then(() => server.listen(PORT, () => console.log(`CMS API ouvindo na porta ${ PORT }`)))
    .catch(error =>
    {
        console.error(error);
        process.exit(1);
    });
