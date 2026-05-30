const User = require('../models/User')
const bcrypt = require('bcryptjs')
const { generateToken } = require('../helpers/auth_helper')

const register = async (req, res) => {
    try {
        const { nome, email, senha } = req.body

        const userExists = await User.findOne({ where: { email } })
        if (userExists) {
            return res.status(400).json({ message: 'Email já cadastrado' })
        }

        const senhaCriptografada = await bcrypt.hash(senha, 10)

        const user = await User.create({
            nome,
            email,
            senha: senhaCriptografada
        })

        const token = generateToken(user.id)

        res.status(201).json({ message: 'Usuário criado com sucesso', token, user: { id: user.id, nome: user.nome, email: user.email, foto_perfil: user.foto_perfil, foto_capa: user.foto_capa } })
    } catch (error) {
        res.status(500).json({ message: 'Erro ao cadastrar usuário', error })
    }
}

const login = async (req, res) => {
    try {
        const { email, senha } = req.body

        const user = await User.findOne({ where: { email } })
        if (!user) {
            return res.status(404).json({ message: 'Usuário não encontrado' })
        }

        const senhaCorreta = await bcrypt.compare(senha, user.senha)
        if (!senhaCorreta) {
            return res.status(401).json({ message: 'Senha incorreta' })
        }

        const token = generateToken(user.id)

        res.status(200).json({ message: 'Login realizado com sucesso', token, user: { id: user.id, nome: user.nome, email: user.email, foto_perfil: user.foto_perfil, foto_capa: user.foto_capa } })
    } catch (error) {
        res.status(500).json({ message: 'Erro ao fazer login', error })
    }
}

module.exports = { register, login }