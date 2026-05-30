const { DataTypes } = require('sequelize')
const db = require('../db/conn')
const User = require('./User')

const Game = db.define('Game', {
    id: {
        type: DataTypes.INTEGER,
        autoIncrement: true,
        primaryKey: true
    },
    rawg_id: {
        type: DataTypes.INTEGER,
        allowNull: false
    },
    nome: {
        type: DataTypes.STRING,
        allowNull: false
    },
    capa: {
        type: DataTypes.STRING,
        allowNull: true
    },
    nota: {
        type: DataTypes.FLOAT,
        allowNull: true
    },
    genero: {
        type: DataTypes.STRING,
        allowNull: true
    },
    status: {
        type: DataTypes.ENUM('quero_comprar', 'jogando', 'zerado'),
        allowNull: false,
        defaultValue: 'quero_comprar'
    },
    preco: {
        type: DataTypes.FLOAT,
        allowNull: true
    },
    nota_pessoal: {
        type: DataTypes.FLOAT,
        allowNull: true
    },
    user_id: {
        type: DataTypes.INTEGER,
        allowNull: false
    }
}, {
    tableName: 'games',
    timestamps: true
})

Game.belongsTo(User, { foreignKey: 'user_id' })
User.hasMany(Game, { foreignKey: 'user_id' })

module.exports = Game