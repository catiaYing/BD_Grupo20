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