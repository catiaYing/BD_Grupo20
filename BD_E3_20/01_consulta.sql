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