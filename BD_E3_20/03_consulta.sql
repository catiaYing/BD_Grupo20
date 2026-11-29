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