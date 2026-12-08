use('bd020');

db.cartaz.aggregate([
    {
        $unwind: "$concertos"
    },
    {
        $group: {
            _id: "$concertos.artista.genero",
            numero_concertos: { $sum: 1 }
        }
    },
    {
        $sort: {
            numero_concertos: -1
        }
    }
]);