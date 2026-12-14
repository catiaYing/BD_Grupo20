
// =====================================================
// Bases de Dados 2026/2027 - Projeto Etapa 4
// Projeto BANDyApp - Etapa 4
// Grupo 20
// =====================================================


use('bd020');
// Remover a coleção anterior para evitar duplicações
db.cartaz.drop();



// =====================================================
// 1. Criação da coleção cartaz e validação do esquema
// Elemento 2
// =====================================================

db.createCollection("cartaz", {
    validator: {
        $jsonSchema: {
            bsonType: "object",
            required: ["festival", "ano", "concertos"],
            properties: {
                festival: {
                    bsonType: "string"
                },
                ano: {
                    bsonType: "int"
                },
                concertos: {
                    bsonType: "array",
                    items: {
                        bsonType: "object",
                        required: ["data", "artista", "inicio", "fim"],
                        properties: {
                            data: {
                                bsonType: "string"
                            },
                            artista: {
                                bsonType: "object",
                                required: ["nome", "genero", "tipo"],
                                properties: {
                                    nome: {
                                        bsonType: "string"
                                    },
                                    genero: {
                                        bsonType: "string"
                                    },
                                    tipo: {
                                        bsonType: "string",
                                        enum: ["artista", "grupo"]
                                    }
                                }
                            },
                            inicio: {
                                bsonType: "string"
                            },
                            fim: {
                                bsonType: "string"
                            }
                        }
                    }
                }
            }
        }
    },
    validationLevel: "strict",
    validationAction: "error"
});

// =====================================================
// 2. Inserção do cartaz do Festival Atlântico 2026
// Elemento 2
// =====================================================

db.cartaz.insertMany([
    {
        festival: "Festival Atlântico",
        ano: 2026,
        concertos: [
            // Dia 25 de junho
            {
                data: "2026-06-25",
                artista: {
                    nome: "Tiago Brisa",
                    genero: "indie",
                    tipo: "artista"
                },
                inicio: "16:00",
                fim: "17:00"
            },
            {
                data: "2026-06-25",
                artista: {
                    nome: "Leonor Faria",
                    genero: "indie",
                    tipo: "artista"
                },
                inicio: "17:30",
                fim: "18:45"
            },
            {
                data: "2026-06-25",
                artista: {
                    nome: "Raiz Africana",
                    genero: "world",
                    tipo: "grupo"
                },
                inicio: "19:15",
                fim: "20:30"
            },
            {
                data: "2026-06-25",
                artista: {
                    nome: "Quarteto Azul",
                    genero: "jazz",
                    tipo: "grupo"
                },
                inicio: "21:00",
                fim: "22:30"
            },
            {
                data: "2026-06-25",
                artista: {
                    nome: "Duarte Mar",
                    genero: "jazz",
                    tipo: "artista"
                },
                inicio: "23:00",
                fim: "23:59"
            },

            // Dia 26 de junho
            {
                data: "2026-06-26",
                artista: {
                    nome: "Rita Valadares",
                    genero: "fado",
                    tipo: "artista"
                },
                inicio: "17:00",
                fim: "18:15"
            },
            {
                data: "2026-06-26",
                artista: {
                    nome: "Ferro Velho",
                    genero: "metal",
                    tipo: "grupo"
                },
                inicio: "18:45",
                fim: "20:00"
            },
            {
                data: "2026-06-26",
                artista: {
                    nome: "Trovoada",
                    genero: "metal",
                    tipo: "grupo"
                },
                inicio: "20:30",
                fim: "22:00"
            },
            {
                data: "2026-06-26",
                artista: {
                    nome: "Bruno Estrela",
                    genero: "rock",
                    tipo: "artista"
                },
                inicio: "22:30",
                fim: "23:59"
            },

            // Dia 27 de junho
            {
                data: "2026-06-27",
                artista: {
                    nome: "MC Ribeira",
                    genero: "hip-hop",
                    tipo: "artista"
                },
                inicio: "17:00",
                fim: "18:15"
            },
            {
                data: "2026-06-27",
                artista: {
                    nome: "Os Satélites",
                    genero: "pop",
                    tipo: "grupo"
                },
                inicio: "18:45",
                fim: "20:00"
            },
            {
                data: "2026-06-27",
                artista: {
                    nome: "Kalunga Beat",
                    genero: "hip-hop",
                    tipo: "grupo"
                },
                inicio: "20:30",
                fim: "22:00"
            },
            {
                data: "2026-06-27",
                artista: {
                    nome: "Os Faroleiros",
                    genero: "rock",
                    tipo: "grupo"
                },
                inicio: "22:30",
                fim: "23:59"
            }
        ]
    }
]);

// =====================================================
// 3. Importação do ficheiro BD_E4_eventos.json
// Elemento 3
// ====================================================

// Comando mongoimport:
// mongoimport --uri "mongodb://UTILIZADOR:PASSWORD@appserver.alunos.di.fc.ul.pt:27017/bd020" --collection eventos --file BD_E4_eventos.json --jsonArray --drop

// =====================================================
// 4. Interrogações
// =====================================================


// Interrogação 1 - Elemento 2
// Cartaz do Festival Atlântico 2026: para cada concerto,
// a data, o nome do artista, a hora de início e a hora de fim.

db.cartaz.aggregate([
    {
        $match: {
            festival: "Festival Atlântico",
            ano: 2026
        }
    },
    {
        $unwind: "$concertos"
    },
    {
        $project: {
            _id: 0,
            data: "$concertos.data",
            artista: "$concertos.artista.nome",
            inicio: "$concertos.inicio",
            fim: "$concertos.fim"
        }
    },
    {
        $sort: {
            data: 1,
            inicio: 1
        }
    }
]);

// Interrogação 2 - Elemento 2
// Número de concertos de cada género musical no cartaz,
// por ordem decrescente do número de concertos.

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

// Interrogação 3 - Elemento 3
// A zona Bar Norte passou a chamar-se Bar do Lago.
// Atualizar todos os eventos dessa zona.
db.eventos.updateMany(
    { zona: "Bar Norte" },
    { $set: { zona: "Bar do Lago" } }
);


// Interrogação 4 - Elemento 4
// Os cinco titulares que mais gastaram em pagamentos
// nas edições de 2026, com o valor total e o número de
// pagamentos, por ordem decrescente do valor total.

db.eventos.aggregate([
    {
        $match: {
            tipo: "pagamento",
            ano: 2026
        }
    },
    {
        $group: {
            _id: "$titular",
            valor_total: { $sum: "$valor" },
            numero_pagamentos: { $sum: 1 }
        }
    },
    {
        $sort: {
            valor_total: -1
        }
    },
    {
        $limit: 5
    },
    {
        $project: {
            _id: 0,
            titular: "$_id",
            valor_total: 1,
            numero_pagamentos: 1
        }
    }
]);
