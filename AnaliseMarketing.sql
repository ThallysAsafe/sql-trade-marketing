
-- ----------------------------------------------------------------------------
-- 1. SANITY CHECK (Conhecendo o Terreno)
-- Antes de analisar, precisamos entender o que tem na base.
-- ----------------------------------------------------------------------------

-- Quais são as marcas (brands) que estamos monitorando?
SELECT *
FROM partition_collects.answer_collects_offers
where collection_date between '2025-11-01' and '2025-11-28' and title like '%SMARTPHONE%' and status = 'AVAILABLE'
ORDER BY brand;

-- Quantidade de ofertas por Marketplace (Onde meus produtos estão sendo vendidos?)
SELECT marketplace, COUNT(*) as total_ofertas
FROM partition_collects.answer_collects_offers
WHERE collection_date >= '2025-11-01' AND collection_date  < '2025-11-28' and title like '%SMARTPHONE%'
GROUP BY marketplace
ORDER BY total_ofertas DESC;

-- Qualidade do Cadastro: Produtos sem marca definida (Erro de Merchandising/Cadastro)
SELECT COUNT(*) as produtos_sem_marca
FROM partition_collects.answer_collects_offers
WHERE collection_date >= '2025-11-01' AND collection_date  < '2025-11-28' and title like '%SMARTPHONE%' and brand IS NULL OR brand = '';

-- ----------------------------------------------------------------------------
-- 2. KPI: DISPONIBILIDADE E RUPTURA
-- O produto está disponível para o Shopper comprar?
-- ----------------------------------------------------------------------------


-- Verificando o Status das ofertas (AVAILABLE vs UNAVAILABLE)
-- Se estiver UNAVAILABLE, temos RUPTURA de estoque.
SELECT 
    status, 
    COUNT(*) as qtd_produtos
FROM partition_collects.answer_collects_offers
WHERE collection_date >= '2025-11-01' AND collection_date  < '2025-11-28' and title like '%SMARTPHONE%' and status in ('AVAILABLE', 'UNAVAILABLE')
GROUP BY status;

-- Detalhando a Ruptura: Quais produtos específicos estão indisponíveis agora?
SELECT 
    title, 
    seller, 
    marketplace, 
    collection_date
from partition_collects.answer_collects_offers
WHERE collection_date >= '2025-11-01' AND collection_date  < '2025-11-28' and title like '%SMARTPHONE%' and status = 'UNAVAILABLE' -- Ajuste aqui conforme o texto exato da sua base
LIMIT 20;

-- ----------------------------------------------------------------------------
-- 3. KPI: SHARE DE GÔNDOLA DIGITAL (VISIBILIDADE)
-- Quem domina a "prateleira infinita" do site?
-- ----------------------------------------------------------------------------

-- Share of Shelf: Qual a % de participação de cada marca no total de ofertas?
-- "Quem tem mais anúncios, aparece mais."
SELECT 
    brand,
    COUNT(*) as total_anuncios,
    ROUND((COUNT(*) * 100.0 / (SELECT COUNT(*) FROM partition_collects.answer_collects_offers WHERE collection_date >= '2025-11-01' AND collection_date  < '2025-11-28' and title like '%SMARTPHONE%')), 2) as share_gondola_pct
from partition_collects.answer_collects_offers
WHERE collection_date >= '2025-11-01' AND collection_date  < '2025-11-28' and title like '%SMARTPHONE%' and brand IS NOT NULL
GROUP BY brand
ORDER BY total_anuncios desc
limit 5;

-- ----------------------------------------------------------------------------
-- 4. KPI: PREÇO E COMPETITIVIDADE (PRICING)
-- Estamos caros ou baratos? (Fator decisivo para o Shopper)
-- ----------------------------------------------------------------------------

-- Média de Preço por Marca (Quem é Premium vs. Quem é Entrada?)
SELECT 
    brand,
    ROUND(AVG(spot_price)::numeric, 2) as preco_medio_vista
from partition_collects.answer_collects_offers
WHERE collection_date >= '2025-11-01' AND collection_date  < '2025-11-28' and title like '%SMARTPHONE%' and spot_price > 0 and 
GROUP BY brand
ORDER BY preco_medio_vista DESC;

-- Ranking de Descontos: Quais produtos estão com promoções agressivas?
-- (Comparando Preço "De" vs Preço "Por")
SELECT 
    title, 
    marketplace,
    price_from as preco_original,
    spot_price as preco_atual,
    ROUND((((price_from - spot_price) / NULLIF(price_from, 0)) * 100)::numeric, 2) AS percentual_desconto
from partition_collects.answer_collects_offers
WHERE collection_date >= '2025-11-01' AND collection_date  < '2025-11-28' and title like '%SMARTPHONE%' and price_from > spot_price
ORDER BY percentual_desconto DESC
LIMIT 20;

-- Análise de Parcelamento (Alavanca de Vendas)
-- Produtos caros com poucas parcelas têm baixo Sell-out.
SELECT 
    title,
    spot_price,
    forward_price,       
    installment_number as qtd_parcelas,  
    installment_value as valor_parcela,
    marketplace
from partition_collects.answer_collects_offers
WHERE collection_date >= '2025-11-01' AND collection_date  < '2025-11-28' and title like '%SMARTPHONE%' and title LIKE '%SAMSUNG%' -- Exemplo: Filtrando Samsung
ORDER BY installment_number DESC; 

-- ----------------------------------------------------------------------------
-- 5. KPI: INTELIGÊNCIA DE PREÇO (JUROS)
-- O cliente está pagando juros "escondidos"?
-- ----------------------------------------------------------------------------

SELECT 
    title,
    seller,
    installment_number,
    spot_price as preco_vista,
    forward_price AS preco_prazo,
    CASE 
        WHEN forward_price > spot_price THEN 'SIM'
        ELSE 'NÃO'
    END AS cobra_juros,
    (forward_price - spot_price) AS valor_juros_reais
from partition_collects.answer_collects_offers
WHERE collection_date >= '2025-11-01' AND collection_date  < '2025-11-28' and title like '%SMARTPHONE%' and title LIKE '%IPHONE%' -- Exemplo: Focando em produtos de alto valor
ORDER BY valor_juros_reais DESC;

-- ----------------------------------------------------------------------------
-- 6. DISPUTA DE BUYBOX (POTENCIAL DE SELL-OUT)
-- Quem tem o menor preço para o mesmo produto? 
-- (Assumimos que o menor preço leva a venda/Sell-out)
-- ----------------------------------------------------------------------------

SELECT 
    title_soft,
    MIN(spot_price) as melhor_preco,
    MAX(spot_price) as pior_preco,
    COUNT(*) as qtd_competidores 
from partition_collects.answer_collects_offers
WHERE collection_date >= '2025-11-01' AND collection_date  < '2025-11-28' and title like '%SMARTPHONE%' and title LIKE '%GALAXY%' and spot_price > 0-- Exemplo genérico
GROUP BY title_soft
HAVING COUNT(*) > 1 
ORDER BY melhor_preco ASC;