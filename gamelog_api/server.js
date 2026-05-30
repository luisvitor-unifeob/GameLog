const express = require('express')
const cors = require('cors')
const db = require('./db/conn')

const AuthRoutes = require('./routes/AuthRoutes')
const GameRoutes = require('./routes/GameRoutes')
const PerfilRoutes = require('./routes/PerfilRoutes')

const app = express()

app.use(express.json({ limit: '10mb' }))
app.use(cors({ credentials: true, origin: '*' }))

app.use('/auth', AuthRoutes)
app.use('/games', GameRoutes)
app.use('/perfil', PerfilRoutes)

db.sync({ alter: true })
    .then(() => {
        app.listen(3000, () => console.log('API rodando na porta 3000'))
    })
    .catch(error => {
        console.log('Erro ao conectar no banco:', error)
    })