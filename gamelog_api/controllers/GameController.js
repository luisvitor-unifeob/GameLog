const Game = require('../models/Game')
const axios = require('axios')

const ITAD_KEY = 'ac03924c06e38de183e3df341ab83846e0361e6a'

const salvarGame = async (req, res) => {
    try {
        const { rawg_id, nome, capa, nota, genero, status, preco, nota_pessoal } = req.body
        const user_id = req.userId

        const gameExiste = await Game.findOne({ where: { rawg_id, user_id } })
        if (gameExiste) {
            return res.status(400).json({ message: 'Jogo já salvo na biblioteca' })
        }

        const game = await Game.create({
            rawg_id, nome, capa, nota, genero, status, preco, nota_pessoal, user_id
        })

        res.status(201).json({ message: 'Jogo salvo com sucesso', game })
    } catch (error) {
        res.status(500).json({ message: 'Erro ao salvar jogo', error })
    }
}

const listarGames = async (req, res) => {
    try {
        const user_id = req.userId
        const games = await Game.findAll({ where: { user_id } })
        res.status(200).json(games)
    } catch (error) {
        res.status(500).json({ message: 'Erro ao listar jogos', error })
    }
}

const deletarGame = async (req, res) => {
    try {
        const { id } = req.params
        const user_id = req.userId

        const game = await Game.findOne({ where: { id, user_id } })
        if (!game) {
            return res.status(404).json({ message: 'Jogo não encontrado' })
        }

        await game.destroy()
        res.status(200).json({ message: 'Jogo removido com sucesso' })
    } catch (error) {
        res.status(500).json({ message: 'Erro ao deletar jogo', error })
    }
}

const atualizarStatus = async (req, res) => {
    try {
        const { id } = req.params
        const { status } = req.body
        const user_id = req.userId

        const game = await Game.findOne({ where: { id, user_id } })
        if (!game) {
            return res.status(404).json({ message: 'Jogo não encontrado' })
        }

        await game.update({ status })
        res.status(200).json({ message: 'Status atualizado com sucesso', game })
    } catch (error) {
        res.status(500).json({ message: 'Erro ao atualizar status', error })
    }
}

const atualizarNota = async (req, res) => {
    try {
        const { id } = req.params
        const { nota_pessoal } = req.body
        const user_id = req.userId

        const game = await Game.findOne({ where: { id, user_id } })
        if (!game) {
            return res.status(404).json({ message: 'Jogo não encontrado' })
        }

        await game.update({ nota_pessoal })
        res.status(200).json({ message: 'Nota atualizada com sucesso', game })
    } catch (error) {
        res.status(500).json({ message: 'Erro ao atualizar nota', error })
    }
}

const buscarPrecos = async (req, res) => {
    try {
        const { nome } = req.query

        const buscaResp = await axios.get('https://api.isthereanydeal.com/games/search/v1', {
            params: { key: ITAD_KEY, title: nome, results: 1 }
        })

        if (!buscaResp.data || buscaResp.data.length === 0) {
            return res.status(200).json({ precos: [] })
        }

        const gameId = buscaResp.data[0].id

        const precosResp = await axios.post(
            `https://api.isthereanydeal.com/games/prices/v3?key=${ITAD_KEY}&country=BR&shops=61,16,50`,
            [gameId]
        )

        const lojas = precosResp.data?.[0]?.deals || []

        const lojasDesejadas = [
            { id: 61, nome: 'Steam' },
            { id: 16, nome: 'Epic Games' },
            { id: 50, nome: 'Nuuvem' },
        ]

        const precos = lojasDesejadas.map(loja => {
            const deal = lojas.find(d => d.shop.id === loja.id)
            return {
                loja: loja.nome,
                shopId: loja.id,
                preco: deal ? deal.price.amount : null,
                disponivel: !!deal,
                url: deal ? deal.url : null,
                destaque: true
            }
        })

        res.status(200).json({ precos })
    } catch (error) {
        console.log('Erro buscarPrecos:', error.message)
        res.status(500).json({ message: 'Erro ao buscar preços', error: error.message })
    }
}

module.exports = { salvarGame, listarGames, deletarGame, atualizarStatus, atualizarNota, buscarPrecos }