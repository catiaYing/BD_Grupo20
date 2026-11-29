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