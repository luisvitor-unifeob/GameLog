const router = require('express').Router()
const { salvarGame, listarGames, deletarGame, atualizarStatus, atualizarNota, buscarPrecos } = require('../controllers/GameController')
const { verifyToken } = require('../helpers/auth_helper')

router.get('/precos', verifyToken, buscarPrecos)
router.post('/', verifyToken, salvarGame)
router.get('/', verifyToken, listarGames)
router.delete('/:id', verifyToken, deletarGame)
router.put('/:id/status', verifyToken, atualizarStatus)
router.put('/:id/nota', verifyToken, atualizarNota)

module.exports = router