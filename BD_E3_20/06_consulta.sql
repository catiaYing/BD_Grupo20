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