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