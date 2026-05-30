const User = require('../models/User')

const getPerfil = async (req, res) => {
    try {
        const user = await User.findByPk(req.userId, {
            attributes: ['id', 'nome', 'email', 'foto_perfil', 'foto_capa']
        })
        if (!user) return res.status(404).json({ message: 'Usuário não encontrado' })
        res.status(200).json(user)
    } catch (error) {
        res.status(500).json({ message: 'Erro ao buscar perfil', error })
    }
}

const atualizarPerfil = async (req, res) => {
    try {
        const { nome, foto_perfil, foto_capa } = req.body
        const user = await User.findByPk(req.userId)
        if (!user) return res.status(404).json({ message: 'Usuário não encontrado' })

        await user.update({ nome, foto_perfil, foto_capa })
        res.status(200).json({ message: 'Perfil atualizado com sucesso', user: { id: user.id, nome: user.nome, email: user.email, foto_perfil: user.foto_perfil, foto_capa: user.foto_capa } })
    } catch (error) {
        res.status(500).json({ message: 'Erro ao atualizar perfil', error })
    }
}

module.exports = { getPerfil, atualizarPerfil }