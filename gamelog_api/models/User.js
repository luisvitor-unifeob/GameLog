const { DataTypes } = require('sequelize')
const db = require('../db/conn')

const User = db.define('User', {
    id: {
        type: DataTypes.INTEGER,
        autoIncrement: true,
        primaryKey: true
    },
    nome: {
        type: DataTypes.STRING,
        allowNull: false
    },
    email: {
        type: DataTypes.STRING,
        allowNull: false,
        unique: true
    },
    senha: {
        type: DataTypes.STRING,
        allowNull: false
    },
    foto_perfil: {
        type: DataTypes.TEXT,
        allowNull: true
    },
    foto_capa: {
        type: DataTypes.TEXT,
        allowNull: true
    }
}, {
    tableName: 'usuarios',
    timestamps: true
})

module.exports = User