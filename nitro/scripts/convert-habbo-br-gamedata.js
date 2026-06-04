const fs = require('fs');
const path = require('path');
const { parseStringPromise } = require('../nitro-converter/node_modules/xml2js');

const root = path.resolve(__dirname, '..');
const productDataPath = process.argv[2] || path.join(root, 'nitro-swf/gamedata/productdata.txt');
const furniXmlPath = process.argv[3] || path.join(root, 'nitro-swf/gamedata/furnidata.xml');
const translatedProductDataPath = process.env.TRANSLATE_PRODUCTDATA_PATH || '';
const translatedFurniDataPath = process.env.TRANSLATE_FURNIDATA_PATH || '';

function first(value, fallback = '') {
    return Array.isArray(value) && value.length ? value[0] : fallback;
}

function intValue(value, fallback = 0) {
    const parsed = parseInt(first(value, fallback), 10);
    return Number.isNaN(parsed) ? fallback : parsed;
}

function boolValue(value) {
    return intValue(value, 0) === 1;
}

function mapFurnitureType(type, xml) {
    const item = {
        id: intValue([xml.$ && xml.$.id]),
        classname: (xml.$ && xml.$.classname) || '',
        revision: intValue(xml.revision),
        category: first(xml.category, 'unknown')
    };

    if (type === 'floor') {
        const colors = [];

        for (const partcolors of (xml.partcolors || [])) {
            for (const color of (partcolors.color || [])) {
                const code = String(color || '');
                colors.push(code.charAt(0) === '#' ? code : `#${code}`);
            }
        }

        item.defaultdir = intValue(xml.defaultdir);
        item.xdim = intValue(xml.xdim);
        item.ydim = intValue(xml.ydim);
        item.partcolors = { color: colors };
    }

    item.name = first(xml.name);
    item.description = first(xml.description);
    item.adurl = first(xml.adurl);
    item.offerid = intValue(xml.offerid);
    item.buyout = boolValue(xml.buyout);
    item.rentofferid = intValue(xml.rentofferid);
    item.rentbuyout = boolValue(xml.rentbuyout);
    item.bc = boolValue(xml.bc);
    item.excludeddynamic = boolValue(xml.excludeddynamic);
    item.customparams = first(xml.customparams);
    item.specialtype = intValue(xml.specialtype);

    if (type === 'floor') {
        item.canstandon = boolValue(xml.canstandon);
        item.cansiton = boolValue(xml.cansiton);
        item.canlayon = boolValue(xml.canlayon);
    }

    item.furniline = first(xml.furniline);
    item.environment = first(xml.environment);
    item.rare = boolValue(xml.rare);

    return item;
}

function parseLegacyProductData(text) {
    const products = [];
    const parts = text.replace(/"{1,}/g, '').split(/\n\r{1,}|\n{1,}|\r{1,}/mg);

    for (const part of parts) {
        const entries = part.match(/\[+?((.)*?)\]/g);

        if (!entries) continue;

        for (const entry of entries) {
            let value = entry.replace(/\[{1,}/mg, '');
            value = value.replace(/\]{1,}/mg, '');
            value = value.replace('[[', '');
            value = value.replace('[', '');

            const pieces = value.split(',');
            const code = pieces.shift() || '';
            const name = pieces.shift() || '';
            const description = pieces.join(',');

            products.push({ code, name, description });
        }
    }

    return products;
}

async function parseProductData(text) {
    if (text.trim().startsWith('<?xml')) {
        const productXml = await parseStringPromise(text);

        return (productXml.productdata.product || []).map(product => ({
            code: (product.$ && product.$.code) || '',
            name: first(product.name),
            description: first(product.description)
        }));
    }

    return parseLegacyProductData(text);
}

function shouldUseTranslation(value) {
    if (!value) return false;

    const trimmed = String(value).trim();

    return !!trimmed && !trimmed.startsWith('$') && !/\s(?:name|desc)$/.test(trimmed);
}

async function getFurnitureTranslations(filePath) {
    if (!filePath || !fs.existsSync(filePath)) return new Map();

    const xmlContent = fs.readFileSync(filePath, 'utf8');
    const xml = await parseStringPromise(xmlContent.replace(/&/g, '&amp;'));
    const translations = new Map();

    for (const collection of [first(xml.furnidata.roomitemtypes, {}), first(xml.furnidata.wallitemtypes, {})]) {
        for (const item of (collection.furnitype || [])) {
            const classname = (item.$ && item.$.classname) || '';

            if (!classname) continue;

            translations.set(classname, {
                name: first(item.name),
                description: first(item.description)
            });
        }
    }

    return translations;
}

async function main() {
    const productContent = fs.readFileSync(productDataPath, 'utf8');
    const products = await parseProductData(productContent);

    if (translatedProductDataPath && fs.existsSync(translatedProductDataPath)) {
        const translatedProducts = await parseProductData(fs.readFileSync(translatedProductDataPath, 'utf8'));
        const translations = new Map(translatedProducts.map(product => [product.code, product]));

        for (const product of products) {
            const translated = translations.get(product.code);

            if (!translated) continue;

            if (shouldUseTranslation(translated.name)) product.name = translated.name;
            if (shouldUseTranslation(translated.description)) product.description = translated.description;
        }
    }

    const productData = { productdata: { product: products } };
    const legacyProductData = JSON.stringify(products.map(product => [
        product.code,
        product.name,
        product.description
    ]));

    const furniXmlContent = fs.readFileSync(furniXmlPath, 'utf8');
    const furniXml = await parseStringPromise(furniXmlContent.replace(/&/g, '&amp;'));
    const furnidata = {};
    const furnitureTranslations = await getFurnitureTranslations(translatedFurniDataPath);
    const floorTypes = first(furniXml.furnidata.roomitemtypes, {}).furnitype || [];
    const wallTypes = first(furniXml.furnidata.wallitemtypes, {}).furnitype || [];

    if (floorTypes.length) {
        furnidata.roomitemtypes = {
            furnitype: floorTypes.map(item => {
                const mapped = mapFurnitureType('floor', item);
                const translated = furnitureTranslations.get(mapped.classname);

                if (translated) {
                    if (shouldUseTranslation(translated.name)) mapped.name = translated.name;
                    if (shouldUseTranslation(translated.description)) mapped.description = translated.description;
                }

                return mapped;
            })
        };
    }

    if (wallTypes.length) {
        furnidata.wallitemtypes = {
            furnitype: wallTypes.map(item => {
                const mapped = mapFurnitureType('wall', item);
                const translated = furnitureTranslations.get(mapped.classname);

                if (translated) {
                    if (shouldUseTranslation(translated.name)) mapped.name = translated.name;
                    if (shouldUseTranslation(translated.description)) mapped.description = translated.description;
                }

                return mapped;
            })
        };
    }

    fs.writeFileSync(path.join(root, 'nitro-swf/gamedata/productdata.txt'), legacyProductData, 'utf8');
    fs.writeFileSync(path.join(root, 'nitro-swf/gamedata/furnidata.xml'), furniXmlContent, 'utf8');
    fs.writeFileSync(path.join(root, 'nitro-assets/gamedata/ProductData.json'), JSON.stringify(productData), 'utf8');
    fs.writeFileSync(path.join(root, 'nitro-assets/gamedata/FurnitureData.json'), JSON.stringify(furnidata), 'utf8');

    console.log(`ProductData: ${products.length} produtos`);
    console.log(`FurnitureData: ${floorTypes.length} mobis de chão, ${wallTypes.length} mobis de parede`);
}

main().catch(error => {
    console.error(error);
    process.exit(1);
});
