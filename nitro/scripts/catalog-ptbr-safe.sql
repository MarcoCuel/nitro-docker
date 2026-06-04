SET NAMES utf8mb4;

UPDATE catalog_pages SET caption = CASE caption
    WHEN 'Front Page' THEN 'Página inicial'
    WHEN 'Furni' THEN 'Mobis'
    WHEN 'Clothing' THEN 'Roupas'
    WHEN 'Pets' THEN 'Mascotes'
    WHEN 'Bots' THEN 'Bots'
    WHEN 'Credit Furni' THEN 'Mobis de crédito'
    WHEN 'Marketplace' THEN 'Feira Livre'
    WHEN 'My Sales' THEN 'Minhas vendas'
    WHEN 'Offers' THEN 'Ofertas'
    WHEN 'Spaces' THEN 'Visual do quarto'
    WHEN 'Limited Rares' THEN 'Raros limitados'
    WHEN 'By Season' THEN 'Por temporada'
    WHEN 'By Type' THEN 'Por tipo'
    WHEN 'By Line' THEN 'Por linha'
    WHEN 'Indoor Furni' THEN 'Mobis internos'
    WHEN 'Outdoor Furni' THEN 'Mobis externos'
    WHEN 'Room Building' THEN 'Construção de quartos'
    WHEN 'Seating' THEN 'Assentos'
    WHEN 'Tables' THEN 'Mesas'
    WHEN 'Beds' THEN 'Camas'
    WHEN 'Dividers' THEN 'Divisórias'
    WHEN 'Windows' THEN 'Janelas'
    WHEN 'Lighting' THEN 'Iluminação'
    WHEN 'Plants' THEN 'Plantas'
    WHEN 'Rugs' THEN 'Tapetes'
    WHEN 'Gallery' THEN 'Galeria'
    WHEN 'Accessories' THEN 'Acessórios'
    WHEN 'Bathroom' THEN 'Banheiro'
    WHEN 'Kitchen' THEN 'Cozinha'
    WHEN 'Diner' THEN 'Lanchonete'
    WHEN 'Country' THEN 'Campestre'
    WHEN 'Sports' THEN 'Esportes'
    WHEN 'Football' THEN 'Futebol'
    WHEN 'Music Shop' THEN 'Loja de música'
    WHEN 'Habbo Groups' THEN 'Grupos Habbo'
    WHEN 'Groups' THEN 'Grupos'
    WHEN 'Outfits' THEN 'Looks'
    WHEN 'Camera Wall Photo' THEN 'Foto de parede da câmera'
    WHEN 'Badge Display' THEN 'Expositor de emblemas'
    WHEN 'Trophies' THEN 'Troféus'
    WHEN 'Special Trophies' THEN 'Troféus especiais'
    WHEN 'Non-Writable Trophies' THEN 'Troféus sem gravação'
    WHEN 'Wired' THEN 'Wired'
    WHEN 'Triggers' THEN 'Ativadores'
    WHEN 'Effects' THEN 'Efeitos'
    WHEN 'Conditions' THEN 'Condições'
    WHEN 'Add-Ons' THEN 'Complementos'
    WHEN 'Duckets' THEN 'Duckets'
    WHEN 'Ducket Rentals' THEN 'Aluguéis com duckets'
    WHEN 'Ducket Pet Accessories' THEN 'Acessórios de mascote com duckets'
    WHEN 'Builder''s Club' THEN 'Clube do Arquiteto'
    WHEN 'Builder''s Club Birthday' THEN 'Aniversário do Clube do Arquiteto'
    WHEN 'Habbo Club' THEN 'Habbo Club'
    WHEN 'Club Gifts' THEN 'Presentes do clube'
    WHEN 'Collectables' THEN 'Colecionáveis'
    WHEN 'Classics' THEN 'Clássicos'
    WHEN 'Classic Rares' THEN 'Raros clássicos'
    WHEN 'Classic Public Furni' THEN 'Mobis públicos clássicos'
    WHEN 'Classic Lounge' THEN 'Sala clássica'
    WHEN 'Welcome Lounge' THEN 'Sala de boas-vindas'
    WHEN 'Hotel View' THEN 'Vista do hotel'
    WHEN 'New Furni' THEN 'Novos mobis'
    WHEN 'Recent Purchases' THEN 'Compras recentes'
    WHEN 'Targeted Offers' THEN 'Ofertas direcionadas'
    WHEN 'Christmas' THEN 'Natal'
    WHEN 'Halloween' THEN 'Halloween'
    WHEN 'Valentine''s Day' THEN 'Dia dos Namorados'
    WHEN 'Easter' THEN 'Páscoa'
    WHEN 'Chinese New Year' THEN 'Ano Novo Chinês'
    WHEN 'New Year' THEN 'Ano Novo'
    WHEN 'Animals' THEN 'Animais'
    WHEN 'Baby Pet Animals' THEN 'Filhotes de mascotes'
    WHEN 'Pet Animals' THEN 'Mascotes'
    WHEN 'Pet Food' THEN 'Comida para mascotes'
    WHEN 'Dogs' THEN 'Cães'
    WHEN 'Cats' THEN 'Gatos'
    WHEN 'Crocs' THEN 'Crocodilos'
    WHEN 'Terriers' THEN 'Terriers'
    WHEN 'Bears' THEN 'Ursos'
    WHEN 'Bear Cubs' THEN 'Filhotes de urso'
    WHEN 'Pig' THEN 'Porco'
    WHEN 'Pigs' THEN 'Porcos'
    WHEN 'Lions' THEN 'Leões'
    WHEN 'Rhinos' THEN 'Rinocerontes'
    WHEN 'Spiders' THEN 'Aranhas'
    WHEN 'Turtles' THEN 'Tartarugas'
    WHEN 'Chick' THEN 'Pintinho'
    WHEN 'Frogs' THEN 'Sapos'
    WHEN 'Dragons' THEN 'Dragões'
    WHEN 'Cows' THEN 'Vacas'
    WHEN 'Bunny' THEN 'Coelho'
    WHEN 'Bunny Run' THEN 'Corrida de coelhos'
    WHEN 'Base' THEN 'Base'
    WHEN 'Iced' THEN 'Iced'
    WHEN 'Mode' THEN 'Mode'
    WHEN 'Pura' THEN 'Pura'
    WHEN 'Lodge' THEN 'Cabana'
    WHEN 'Plasto' THEN 'Plasto'
    WHEN 'Black Plasto' THEN 'Plasto preto'
    WHEN 'Clear Plasto' THEN 'Plasto transparente'
    WHEN 'Executive' THEN 'Executivo'
    WHEN 'Area' THEN 'Área'
    WHEN 'Asian' THEN 'Asiático'
    WHEN 'Alhambra' THEN 'Alhambra'
    WHEN 'Arctic' THEN 'Ártico'
    WHEN 'Automobile' THEN 'Automóvel'
    WHEN 'Army Bootcamp' THEN 'Campo militar'
    WHEN 'Art Studio' THEN 'Estúdio de arte'
    WHEN 'Art Deco' THEN 'Art Déco'
    WHEN 'Attic' THEN 'Sótão'
    WHEN 'Basement Band Kit' THEN 'Kit de banda de porão'
    WHEN 'Battle Banzai' THEN 'Battle Banzai'
    WHEN 'Battleball' THEN 'Battleball'
    WHEN 'Bazaar Crafting' THEN 'Criação do bazar'
    WHEN 'Bazaar Ingredients' THEN 'Ingredientes do bazar'
    WHEN 'Bling' THEN 'Bling'
    WHEN 'Blocks' THEN 'Blocos'
    WHEN 'Bohemian Festival' THEN 'Festival boêmio'
    WHEN 'Boutique' THEN 'Boutique'
    WHEN 'Breeding Boxes' THEN 'Caixas de reprodução'
    WHEN 'Candy' THEN 'Doces'
    WHEN 'Celestial' THEN 'Celestial'
    WHEN 'Chess' THEN 'Xadrez'
    WHEN 'Chill Modern' THEN 'Chill moderno'
    WHEN 'Coffee House' THEN 'Cafeteria'
    WHEN 'Coral Kingdom' THEN 'Reino dos corais'
    WHEN 'Countdown' THEN 'Contagem regressiva'
    WHEN 'Crafting' THEN 'Criação'
    WHEN 'Cubie' THEN 'Cubie'
    WHEN 'Cursed Caves' THEN 'Cavernas amaldiçoadas'
    WHEN 'Custom Rooms' THEN 'Quartos personalizados'
    WHEN 'Dark Elegant' THEN 'Elegante escuro'
    WHEN 'Dark Iced' THEN 'Iced escuro'
    WHEN 'Dark Pura' THEN 'Pura escuro'
    WHEN 'Dessert Cafe' THEN 'Café de sobremesas'
    WHEN 'Diamond Gift Box' THEN 'Caixa de presente de diamantes'
    WHEN 'Diamond Paintings' THEN 'Pinturas de diamante'
    WHEN 'Dragon Lamps' THEN 'Lâmpadas dragão'
    WHEN 'Dresses' THEN 'Vestidos'
    WHEN 'Dyes' THEN 'Tinturas'
    WHEN 'Ecotron Rewards I' THEN 'Recompensas Ecotron I'
    WHEN 'Ecotron Rewards II' THEN 'Recompensas Ecotron II'
    WHEN 'Elegant' THEN 'Elegante'
    WHEN 'Emerald Rares' THEN 'Raros esmeralda'
    WHEN 'Emojis' THEN 'Emojis'
    WHEN 'Exclusive Clothing' THEN 'Roupas exclusivas'
    ELSE caption
END;

UPDATE catalog_featured_pages SET caption = CASE caption
    WHEN 'Habbo Pet Shop' THEN 'Loja de Mascotes Habbo'
    WHEN 'Clothing Store' THEN 'Loja de roupas'
    WHEN 'Modern Chill Bundle' THEN 'Pacote Moderno Chill'
    WHEN 'Rose Gold Trimmed Balloon' THEN 'Balão Rose Gold com acabamento'
    ELSE caption
END;

UPDATE catalog_pages
SET caption = REPLACE(caption, 'Rares', 'Raros')
WHERE caption LIKE '%Rares%';

UPDATE catalog_pages
SET caption = REPLACE(caption, 'Rare', 'Raro')
WHERE caption LIKE '%Rare%';

UPDATE catalog_pages
SET caption = REPLACE(caption, 'Prizes', 'Prêmios')
WHERE caption LIKE '%Prizes%';

UPDATE catalog_pages
SET caption = REPLACE(caption, 'Rewards', 'Recompensas')
WHERE caption LIKE '%Rewards%';

UPDATE catalog_pages
SET caption = REPLACE(caption, 'Craftables', 'Itens de criação')
WHERE caption LIKE '%Craftables%';

UPDATE catalog_pages
SET caption = REPLACE(caption, 'Crafting', 'Criação')
WHERE caption LIKE '%Crafting%';

UPDATE catalog_pages
SET caption = REPLACE(caption, 'Ingredients', 'Ingredientes')
WHERE caption LIKE '%Ingredients%';

UPDATE catalog_pages
SET caption = REPLACE(caption, 'Crackables', 'Quebráveis')
WHERE caption LIKE '%Crackables%';

UPDATE catalog_pages
SET caption = REPLACE(caption, 'Bonus', 'Bônus')
WHERE caption LIKE '%Bonus%';

UPDATE catalog_pages
SET caption = REPLACE(caption, 'Gifts', 'Presentes')
WHERE caption LIKE '%Gifts%';

UPDATE catalog_pages
SET caption = REPLACE(caption, 'Boxes', 'Caixas')
WHERE caption LIKE '%Boxes%';

UPDATE catalog_pages
SET caption = REPLACE(caption, 'Box', 'Caixa')
WHERE caption LIKE '%Box%';

UPDATE catalog_pages
SET caption = REPLACE(caption, 'Animals', 'Animais')
WHERE caption LIKE '%Animals%';

UPDATE catalog_pages
SET caption = REPLACE(caption, 'Pets', 'Mascotes')
WHERE caption LIKE '%Pets%';

UPDATE catalog_pages
SET caption = REPLACE(caption, 'Pet', 'Mascote')
WHERE caption LIKE '%Pet%';

UPDATE catalog_pages
SET caption = REPLACE(caption, 'Clothing', 'Roupas')
WHERE caption LIKE '%Clothing%';

UPDATE catalog_pages
SET caption = REPLACE(caption, 'Furni', 'Mobis')
WHERE caption LIKE '%Furni%';

UPDATE catalog_pages
SET caption = REPLACE(caption, 'Backgrounds', 'Fundos')
WHERE caption LIKE '%Backgrounds%';

UPDATE catalog_pages
SET caption = REPLACE(caption, 'Trees', 'Árvores')
WHERE caption LIKE '%Trees%';

UPDATE catalog_pages
SET caption = REPLACE(caption, 'Garden', 'Jardim')
WHERE caption LIKE '%Garden%';

UPDATE catalog_pages
SET page_text1 = CASE caption_save
    WHEN 'front_page' THEN ''
    WHEN 'credit_furni' THEN 'A Central de Câmbio Habbo permite converter seus créditos em moeda negociável. Você pode usar essa moeda para negociar mobis ou exibir sua riqueza no quarto.'
    WHEN 'bots' THEN 'Eles andam, falam e são uma ótima adição para qualquer quarto!'
    WHEN 'spaces' THEN 'Pisos, papéis de parede e paisagens: escolha a combinação ideal para o seu quarto.'
    WHEN 'limited_rares' THEN 'Estes itens ficam disponíveis apenas por tempo limitado!'
    WHEN 'guild_frontpage' THEN 'Os Grupos Habbo são uma ótima forma de manter contato com seus amigos e compartilhar interesses. Cada grupo tem um quarto sede que pode ser decorado pelos membros, além de mobis exclusivos personalizáveis com as cores do grupo.'
    WHEN 'clothing_new' THEN 'Ocasiões diferentes pedem looks diferentes. Para usar uma roupa nova, coloque o item no quarto e dê dois cliques para vinculá-lo ao seu avatar.'
    WHEN 'offers' THEN 'A Feira Livre Habbo é uma forma prática e segura de comprar e vender itens.'
    WHEN 'sound_machine' THEN 'Aumente o som! Coloque uma Jukebox no quarto, adicione discos da lista de hits do Habbo Hotel e prepare sua festa.'
    WHEN 'pet_animals' THEN 'Mascotes são moradores do Habbo Hotel, então cada dono precisa saber como cuidar deles. Leia os pontos abaixo para manter seu mascote feliz e saudável.'
    ELSE page_text1
END;

UPDATE catalog_pages
SET page_text2 = CASE caption_save
    WHEN 'furni' THEN 'Loja de Mobis'
    WHEN 'front_page' THEN 'Resgate um código de voucher aqui:'
    WHEN 'offers' THEN 'Como funciona a Feira Livre?'
    WHEN 'pet_animals' THEN 'Algumas coisas que você precisa saber:'
    ELSE page_text2
END;

UPDATE catalog_pages
SET page_text_details = CASE caption_save
    WHEN 'pet_animals' THEN '*Você pode colocar um mascote no seu quarto ou levá-lo para passear em outros quartos.\n*Você não pode trocar seu mascote, mas ele pode seguir você até quartos de amigos.\n*Você pode ter até 50 mascotes no quarto, mas cuide bem de todos!\n\n*Cuide do seu mascote com comida, água e petiscos. Veja os acessórios de mascotes.\n*Desbloqueie emblemas e conquistas treinando seu mascote.'
    ELSE page_text_details
END;

UPDATE catalog_pages
SET page_text_teaser = CASE caption_save
    WHEN 'pet_animals' THEN 'Clique no seu mascote e use o botão "Treinar" para ver comandos que ajudam a evoluir rapidamente.'
    ELSE page_text_teaser
END;

UPDATE catalog_pages
SET page_text2 = 'Resgate um código de voucher aqui:'
WHERE id = 1;

UPDATE catalog_pages
SET page_text1 = 'Estes itens ficam disponíveis apenas por tempo limitado!'
WHERE id = 14;

UPDATE catalog_pages
SET page_text1 = 'Os Grupos Habbo são uma ótima forma de manter contato com seus amigos e compartilhar interesses. Cada grupo tem um quarto sede que pode ser decorado pelos membros, além de mobis exclusivos personalizáveis com as cores do grupo.'
WHERE id = 107;

UPDATE catalog_pages
SET page_text1 = 'Ocasiões diferentes pedem looks diferentes. Para usar uma roupa nova, coloque o item no quarto e dê dois cliques para vinculá-lo ao seu avatar.'
WHERE id = 200;

UPDATE catalog_pages
SET page_text1 = 'A Feira Livre Habbo é uma forma prática e segura de comprar e vender itens.',
    page_text2 = 'Como funciona a Feira Livre?'
WHERE id = 220;

UPDATE catalog_pages
SET page_text1 = 'Aumente o som! Coloque uma Jukebox no quarto, adicione discos da lista de hits do Habbo Hotel e prepare sua festa.'
WHERE id = 253;

UPDATE catalog_featured_pages
SET image = CASE slot_id
        WHEN 1 THEN 'catalogue/feature_cata/feature_cata_hort_classicbb_bundle.png'
        WHEN 2 THEN 'catalogue/feature_cata/bc_feature.png'
        WHEN 3 THEN 'catalogue/feature_cata/feature_cata_hort_clothes.png'
        WHEN 4 THEN 'catalogue/feature_cata/feature_cata_hort_pets.png'
        ELSE image
    END,
    caption = CASE slot_id
        WHEN 1 THEN 'Mobis públicos clássicos!'
        WHEN 2 THEN 'Blocos do Clube do Arquiteto!'
        WHEN 3 THEN 'Novas roupas!'
        WHEN 4 THEN 'Loja de Mascotes Habbo'
        ELSE caption
    END,
    type = CASE slot_id
        WHEN 1 THEN 'page_name'
        WHEN 2 THEN 'page_name'
        WHEN 3 THEN 'page_name'
        WHEN 4 THEN 'page_name'
        ELSE type
    END,
    page_name = CASE slot_id
        WHEN 1 THEN 'battleball'
        WHEN 2 THEN 'alphabet_blocks'
        WHEN 3 THEN 'new_additions'
        WHEN 4 THEN 'pet_animals'
        ELSE page_name
    END,
    page_id = CASE slot_id
        WHEN 1 THEN 361
        WHEN 2 THEN 117
        WHEN 3 THEN 589
        WHEN 4 THEN 277
        ELSE page_id
    END,
    product_name = CASE slot_id
        WHEN 1 THEN ''
        WHEN 2 THEN ''
        WHEN 3 THEN ''
        WHEN 4 THEN ''
        ELSE product_name
    END;

UPDATE catalog_pages
SET icon_image = 215
WHERE icon_image IN (295, 349);

UPDATE catalog_pages
SET icon_image = CASE icon_image
  WHEN 293 THEN 292
  WHEN 294 THEN 8
  WHEN 500 THEN 263
  WHEN 501 THEN 263
  WHEN 502 THEN 263
  WHEN 503 THEN 263
  WHEN 504 THEN 263
  WHEN 505 THEN 263
  WHEN 1000 THEN 244
  WHEN 1001 THEN 244
  WHEN 1002 THEN 263
  WHEN 1003 THEN 29
  WHEN 1004 THEN 263
  WHEN 1005 THEN 263
  WHEN 1006 THEN 220
  WHEN 1008 THEN 263
  WHEN 1009 THEN 263
  ELSE icon_image
END
WHERE icon_image IN (293, 294, 500, 501, 502, 503, 504, 505, 1000, 1001, 1002, 1003, 1004, 1005, 1006, 1008, 1009);

UPDATE catalog_pages
SET visible = '1',
    enabled = '1',
    caption = 'Presentes do Clube',
    page_text1 = 'Você tem presentes do Habbo Club disponíveis. Escolha um mobi da lista abaixo!'
WHERE page_layout = 'club_gift';

DELETE FROM catalog_items
WHERE page_id IN (SELECT id FROM catalog_pages WHERE page_layout = 'club_gift');

INSERT INTO catalog_items
    (id, item_ids, page_id, catalog_name, cost_credits, cost_points, points_type, amount, limited_stack, limited_sells, order_number, offer_id, song_id, extradata, have_offer, club_only)
SELECT 70001, '2919', id, 'hc_gift_hcc_chair', 0, 0, 0, 1, 0, 0, 1, -1, 0, '0', '1', '1'
FROM catalog_pages WHERE page_layout = 'club_gift';

INSERT INTO catalog_items
    (id, item_ids, page_id, catalog_name, cost_credits, cost_points, points_type, amount, limited_stack, limited_sells, order_number, offer_id, song_id, extradata, have_offer, club_only)
SELECT 70002, '2926', id, 'hc_gift_hcc_crnr', 0, 0, 0, 1, 0, 0, 2, -1, 0, '0', '1', '1'
FROM catalog_pages WHERE page_layout = 'club_gift';

INSERT INTO catalog_items
    (id, item_ids, page_id, catalog_name, cost_credits, cost_points, points_type, amount, limited_stack, limited_sells, order_number, offer_id, song_id, extradata, have_offer, club_only)
SELECT 70003, '2927', id, 'hc_gift_hcc_dvdr', 0, 0, 0, 1, 0, 0, 3, -1, 0, '31', '1', '1'
FROM catalog_pages WHERE page_layout = 'club_gift';

INSERT INTO catalog_items
    (id, item_ids, page_id, catalog_name, cost_credits, cost_points, points_type, amount, limited_stack, limited_sells, order_number, offer_id, song_id, extradata, have_offer, club_only)
SELECT 70004, '2924', id, 'hc_gift_hcc_minibar', 0, 0, 0, 1, 0, 0, 4, -1, 0, '31', '1', '1'
FROM catalog_pages WHERE page_layout = 'club_gift';

INSERT INTO catalog_items
    (id, item_ids, page_id, catalog_name, cost_credits, cost_points, points_type, amount, limited_stack, limited_sells, order_number, offer_id, song_id, extradata, have_offer, club_only)
SELECT 70005, '2917', id, 'hc_gift_hcc_shelf', 0, 0, 0, 1, 0, 0, 5, -1, 0, '62', '1', '1'
FROM catalog_pages WHERE page_layout = 'club_gift';

INSERT INTO catalog_items
    (id, item_ids, page_id, catalog_name, cost_credits, cost_points, points_type, amount, limited_stack, limited_sells, order_number, offer_id, song_id, extradata, have_offer, club_only)
SELECT 70006, '2921', id, 'hc_gift_hcc_sofa', 0, 0, 0, 1, 0, 0, 6, -1, 0, '62', '1', '1'
FROM catalog_pages WHERE page_layout = 'club_gift';

INSERT INTO catalog_items
    (id, item_ids, page_id, catalog_name, cost_credits, cost_points, points_type, amount, limited_stack, limited_sells, order_number, offer_id, song_id, extradata, have_offer, club_only)
SELECT 70007, '2925', id, 'hc_gift_hcc_sofachair', 0, 0, 0, 1, 0, 0, 7, -1, 0, '93', '1', '1'
FROM catalog_pages WHERE page_layout = 'club_gift';

INSERT INTO catalog_items
    (id, item_ids, page_id, catalog_name, cost_credits, cost_points, points_type, amount, limited_stack, limited_sells, order_number, offer_id, song_id, extradata, have_offer, club_only)
SELECT 70008, '2920', id, 'hc_gift_hcc_stool', 0, 0, 0, 1, 0, 0, 8, -1, 0, '93', '1', '1'
FROM catalog_pages WHERE page_layout = 'club_gift';

INSERT INTO catalog_items
    (id, item_ids, page_id, catalog_name, cost_credits, cost_points, points_type, amount, limited_stack, limited_sells, order_number, offer_id, song_id, extradata, have_offer, club_only)
SELECT 70009, '2923', id, 'hc_gift_hcc_table', 0, 0, 0, 1, 0, 0, 9, -1, 0, '124', '1', '1'
FROM catalog_pages WHERE page_layout = 'club_gift';
