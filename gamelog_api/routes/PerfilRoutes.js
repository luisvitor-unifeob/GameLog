const router = require('express').Router()
const { getPerfil, atualizarPerfil } = require('../controllers/PerfilController')
const { verifyToken } = require('../helpers/auth_helper')

router.get('/', verifyToken, getPerfil)
router.put('/', verifyToken, atualizarPerfil)

module.exports = router