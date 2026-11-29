-- Bases de Dados 2026/2027
-- Projeto BANDyApp - Etapa 3
-- Grupo 20


-- 1. Hora de início, hora de fim, nome e género musical
-- do artista de cada concerto do Festival Atlântico
-- no dia 19 de junho de 2025, por ordem de hora de início.

SELECT c.hora_inicio,
       c.hora_fim,
       a.nome,
       a.genero_musical
FROM concerto c
JOIN artista a
    ON a.nome = c.artista
WHERE c.festival = 'Festival Atlântico'
  AND c.data = DATE '2025-06-19'
ORDER BY c.hora_inicio ASC;


-- 2. Nome dos artistas que atuaram no Festival Atlântico
-- em 2025, mas não em 2026.

SELECT c.artista AS nome
FROM concerto c
WHERE c.festival = 'Festival Atlântico'
  AND c.ano = 2025

EXCEPT

SELECT c.artista AS nome
FROM concerto c
WHERE c.festival = 'Festival Atlântico'
  AND c.ano = 2026

ORDER BY nome ASC;


-- 3. Para cada festival, o género musical com mais concertos,
-- considerando todas as edições, e o respetivo número de concertos.
-- Em caso de empate, devem ser apresentados todos os géneros empatados.

SELECT c.festival AS festival,
       a.genero_musical,
       COUNT(*) AS numero_concertos
FROM concerto c
JOIN artista a
     ON c.artista = a.nome
GROUP BY c.festival, a.genero_musical
HAVING COUNT(*) >= ALL (
    SELECT COUNT(*)
    FROM concerto c2
    JOIN artista a2
         ON c2.artista = a2.nome
    WHERE c2.festival = c.festival
    GROUP BY a2.genero_musical
)
ORDER BY c.festival, a.genero_musical;


-- 4. Email dos compradores que compraram mais bilhetes
-- para outras pessoas (titular diferente do comprador) do que
-- para si próprios, com o número de bilhetes comprados para
-- outras pessoas.

SELECT comprador,
       COUNT(*) FILTER (
           WHERE titular <> comprador
       ) AS bilhetes_para_outros
FROM bilhete
GROUP BY comprador
HAVING COUNT(*) FILTER (
           WHERE titular <> comprador
       ) > COUNT(*) FILTER (
           WHERE titular = comprador
       )
ORDER BY comprador;


-- 5. Nome dos artistas que atuaram em todas as edições
-- do Festival Atlântico.

SELECT a.nome
FROM artista a
WHERE NOT EXISTS (
    SELECT 1
    FROM edicao e
    WHERE e.festival = 'Festival Atlântico'
      AND NOT EXISTS (
          SELECT 1
          FROM concerto c
          WHERE c.festival = e.festival
            AND c.ano = e.ano
            AND c.artista = a.nome
      )
);


-- 6. Para cada dia das edições de 2026, o festival, a data,
-- o número de bilhetes com acesso a esse dia e o número de
-- lugares ainda disponíveis (capacidade da edição menos o
-- número de bilhetes), incluindo os dias sem bilhetes vendidos,
-- por ordem de festival e data.
-- Note que um passe geral dá acesso a todos os dias da sua edição.

SELECT d.festival,
       d.data,
       COUNT(b.id_bilhete) AS numero_bilhetes,
       e.capacidade_max - COUNT(b.id_bilhete) AS lugares_disponiveis
FROM dia d
JOIN edicao e
    ON d.festival = e.festival
    AND d.ano = e.ano
LEFT JOIN bilhete b
    ON b.festival = d.festival
    AND b.ano = d.ano
    AND (
        b.tipo = 'geral'
        OR (b.tipo = 'diario' AND b.data = d.data)
    )
WHERE d.ano = 2026
GROUP BY d.festival,
         d.data,
         e.capacidade_max
ORDER BY d.festival,
         d.data;


-- 7. Função preco_pago(p_id_bilhete INTEGER) RETURNS NUMERIC,
-- que devolve o preço pago por um bilhete (RIA-6):
-- o preço do passe da edição, se for um passe geral, ou o
-- preço diário do dia, se for um bilhete diário.
-- Se o bilhete não existir, deve ser lançada uma exceção.
-- Usar a função numa consulta que apresente, para cada edição,
-- o festival, o ano, o número de bilhetes vendidos e a receita total.

CREATE OR REPLACE FUNCTION preco_pago(p_id_bilhete INTEGER)
RETURNS NUMERIC
AS $$
DECLARE
    v_bilhete bilhete%ROWTYPE;
    v_preco NUMERIC;
BEGIN
    SELECT *
    INTO v_bilhete
    FROM bilhete
    WHERE id_bilhete = p_id_bilhete;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'O bilhete % não existe.', p_id_bilhete;
    END IF;

    -- Obter o preço de acordo com o tipo de bilhete
    IF v_bilhete.tipo = 'geral' THEN
        SELECT preco_passe
        INTO v_preco
        FROM edicao
        WHERE festival = v_bilhete.festival
          AND ano = v_bilhete.ano;
    ELSE
        SELECT preco_diario
        INTO v_preco
        FROM dia
        WHERE festival = v_bilhete.festival
          AND ano = v_bilhete.ano
          AND data = v_bilhete.data;
    END IF;

    RETURN v_preco;
END;
$$ LANGUAGE plpgsql;


-- Exemplos de utilização da função

SELECT preco_pago(1);
-- Resultado: 59.00 (bilhete diário)

SELECT preco_pago(2);
-- Resultado: 129.00 (passe geral)

-- Teste de um bilhete inexistente
-- SELECT preco_pago(-1);
-- Resultado: O bilhete -1 não existe.


-- Número de bilhetes vendidos e receita total por edição

SELECT e.festival, e.ano,
       COUNT(b.id_bilhete) AS numero_bilhetes,
       COALESCE(SUM(preco_pago(b.id_bilhete))
           FILTER (WHERE b.id_bilhete IS NOT NULL), 0) AS receita_total
FROM edicao e
LEFT JOIN bilhete b
    ON e.festival = b.festival
    AND e.ano = b.ano
GROUP BY e.festival, e.ano
ORDER BY e.festival, e.ano;


-- 8. Procedimento comprar_bilhete(p_comprador VARCHAR,
-- p_titular VARCHAR, p_festival VARCHAR, p_ano NUMERIC,
-- p_data DATE, p_data_compra DATE,
-- INOUT p_id_bilhete INTEGER DEFAULT NULL),
-- que regista a compra de um bilhete diário para o dia p_data.
-- Antes de inserir o bilhete, o procedimento deve verificar que:
-- a) A edição existe e o dia pertence a essa edição.
-- b) A data de compra não é posterior ao dia do bilhete (RIA-5).
-- c) Há lugar nesse dia, isto é, o número de bilhetes com
-- acesso ao dia (passes gerais da edição e bilhetes diários
-- desse dia) é inferior à capacidade máxima da edição (RIA-4).
-- Se alguma condição falhar, deve ser lançada uma exceção
-- com uma mensagem que a identifique; caso contrário,
-- o bilhete é inserido e o seu identificador é devolvido
-- em p_id_bilhete.f

CREATE OR REPLACE PROCEDURE comprar_bilhete(
    p_comprador VARCHAR,
    p_titular VARCHAR,
    p_festival VARCHAR,
    p_ano NUMERIC,
    p_data DATE,
    p_data_compra DATE,
    INOUT p_id_bilhete INTEGER DEFAULT NULL
)
AS $$
DECLARE
    v_capacidade INTEGER;
    v_num_bilhetes INTEGER;
BEGIN
    -- Verificar se a edição existe
    SELECT capacidade_max
    INTO v_capacidade
    FROM edicao
    WHERE festival = p_festival
      AND ano = p_ano
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'A edição não existe.';
    END IF;

    -- Verificar se o dia pertence à edição
    IF NOT EXISTS (
        SELECT 1
        FROM dia
        WHERE festival = p_festival
          AND ano = p_ano
          AND data = p_data
    ) THEN
        RAISE EXCEPTION 'O dia não pertence à edição.';
    END IF;

    -- Verificar a data de compra (RIA-5)
    IF p_data_compra IS NULL OR p_data_compra > p_data THEN
        RAISE EXCEPTION 'Data de compra inválida.';
    END IF;

    -- Contar os bilhetes com acesso ao dia (RIA-4)
    SELECT COUNT(*)
    INTO v_num_bilhetes
    FROM bilhete
    WHERE festival = p_festival
      AND ano = p_ano
      AND (tipo = 'geral'
           OR (tipo = 'diario' AND data = p_data));

    IF v_num_bilhetes >= v_capacidade THEN
        RAISE EXCEPTION 'Não há lugares disponíveis para este dia.';
    END IF;

    -- Inserir o bilhete diário e devolver o identificador
    INSERT INTO bilhete (
        comprador, titular, data_compra,
        tipo, festival, ano, data
    )
    VALUES (
        p_comprador, p_titular, p_data_compra,
        'diario', p_festival, p_ano, p_data
    )
    RETURNING id_bilhete INTO p_id_bilhete;
END;
$$ LANGUAGE plpgsql;


-- Exemplo de utilização do procedimento
-- Teste 1: Compra válida de um bilhete diário

CALL comprar_bilhete(
    'comprador@exemplo.pt',
    'titular@exemplo.pt',
    'Festival Atlântico',
    2024,
    DATE '2024-06-20',
    DATE '2024-06-01',
    NULL
);

-- Resultado obtido com os dados iniciais: p_id_bilhete = 1415.


-- Testes de validação
-- Os testes seguintes estão comentados porque geram exceções.

/*
-- Teste 2: Edição inexistente

CALL comprar_bilhete(
    'comprador@exemplo.pt',
    'titular@exemplo.pt',
    'Festival Atlântico',
    2099,
    DATE '2099-06-20',
    DATE '2099-06-01',
    NULL
);

-- Resultado esperado: A edição não existe.


-- Teste 3: Dia inexistente na edição

CALL comprar_bilhete(
    'comprador@exemplo.pt',
    'titular@exemplo.pt',
    'Festival Atlântico',
    2024,
    DATE '2024-01-01',
    DATE '2023-12-01',
    NULL
);

-- Resultado esperado: O dia não pertence à edição.


-- Teste 4: Data de compra inválida (RIA-5)

CALL comprar_bilhete(
    'comprador@exemplo.pt',
    'titular@exemplo.pt',
    'Festival Atlântico',
    2024,
    DATE '2024-06-20',
    DATE '2024-06-21',
    NULL
);

-- Resultado esperado: Data de compra inválida.


-- Teste 5: Dia sem lugares disponíveis (RIA-4)

CALL comprar_bilhete(
    'comprador@exemplo.pt',
    'titular@exemplo.pt',
    'Lua Cheia Fest',
    2026,
    DATE '2026-06-26',
    DATE '2026-06-01',
    NULL
);

-- Resultado esperado:
-- Não há lugares disponíveis para este dia.
*/