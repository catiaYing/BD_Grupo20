
// =====================================================
// Bases de Dados 2026/2027
// Projeto BANDyApp - Etapa 4
// Grupo 20
// =====================================================


use('bd020');


// =====================================================
// 1. Criação da coleção cartaz e validação do esquema
// Elemento 1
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



// =====================================================
// 3. Importação do ficheiro BD_E4_eventos.json
// Elemento 3
// =====================================================

// Comando mongoimport:



// =====================================================
// 4. Interrogações
// =====================================================


// Interrogação 1 - Elemento 2
// Cartaz do Festival Atlântico 2026: para cada concerto,
// a data, o nome do artista, a hora de início e a hora de fim.



// Interrogação 2 - Elemento 2
// Número de concertos de cada género musical no cartaz,
// por ordem decrescente do número de concertos.



// Interrogação 3 - Elemento 3
// A zona Bar Norte passou a chamar-se Bar do Lago.
// Atualizar todos os eventos dessa zona.



// Interrogação 4 - Elemento 4
// Os cinco titulares que mais gastaram em pagamentos
// nas edições de 2026, com o valor total e o número de
// pagamentos, por ordem decrescente do valor total.


