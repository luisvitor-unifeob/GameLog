# 🎮 GameLog

Aplicativo mobile desenvolvido em Flutter para gerenciamento de biblioteca de jogos pessoais.

## 📱 Sobre o projeto

O GameLog nasceu da ideia de criar um app onde o jogador possa organizar sua vida gamer em um só lugar. Com ele é possível pesquisar jogos, salvar na biblioteca pessoal, acompanhar preços em tempo real nas principais lojas e montar uma lista de desejos com controle de orçamento.

O projeto foi desenvolvido como atividade da disciplina de Desenvolvimento Mobile, seguindo o padrão de arquitetura ensinado em sala — Provider com ViewModels e Services no Flutter, e Controllers, Routes, Models e Helpers na API REST.

## 🚀 Tecnologias utilizadas

- **Flutter** — Frontend mobile com padrão Provider
- **Node.js + Express** — API REST
- **MySQL** — Banco de dados relacional
- **Sequelize** — ORM para comunicação com o banco
- **JWT (JSON Web Token)** — Autenticação segura
- **BCrypt** — Criptografia de senhas
- **RAWG API** — Base de dados de jogos (capa, descrição, nota, gênero)
- **IsThereAnyDeal API** — Preços em tempo real das lojas
- **Google Translator** — Tradução automática da descrição para português

## 📂 Estrutura do projeto

```
GameLog_app/
├── gamelog/                  # Projeto Flutter
│   └── lib/
│       ├── main.dart         # Entrada do app com MultiProvider
│       └── src/
│           ├── pages/        # Telas do app
│           ├── viewmodel/    # Gerenciamento de estado (Provider)
│           ├── services/     # Comunicação com a API
│           ├── models/       # Modelos de dados
│           ├── helpers/      # Funções auxiliares (auth storage)
│           └── widgets/      # Componentes reutilizáveis
│
└── gamelog_api/              # API Node.js
    ├── server.js             # Entrada da API
    ├── .env                  # Variáveis de ambiente (não commitado)
    ├── db/
    │   └── conn.js           # Conexão com o banco MySQL
    ├── controllers/          # Lógica de negócio
    │   ├── AuthController.js
    │   ├── GameController.js
    │   └── PerfilController.js
    ├── routes/               # Endpoints da API
    │   ├── AuthRoutes.js
    │   ├── GameRoutes.js
    │   └── PerfilRoutes.js
    ├── models/               # Modelos do banco (Sequelize)
    │   ├── User.js
    │   └── Game.js
    └── helpers/              # Funções auxiliares
        └── auth_helper.js    # Geração e verificação de JWT
```

## ✨ Funcionalidades

- 🔐 **Autenticação** — Login e cadastro com JWT, senha criptografada com BCrypt
- 🔍 **Busca de jogos** — Pesquisa na RAWG com descrição traduzida automaticamente para português
- 💰 **Preços em tempo real** — Steam, Epic Games e Nuuvem via IsThereAnyDeal
- 📚 **Biblioteca pessoal** — Jogos separados por status: Jogando (verde) e Zerado (dourado)
- ⭐ **Avaliação** — Nota pessoal para cada jogo da biblioteca
- 🛒 **Lista de desejos** — Jogos que deseja comprar com preços das lojas e controle de orçamento
- 👤 **Perfil** — Foto de perfil, imagem de capa, edição de nome e lista de jogos em andamento
- 🔔 **Inteligência** — O app identifica se o jogo já está na biblioteca ou lista de desejos antes de tentar adicionar novamente

## 🏗️ Como foi desenvolvido

O projeto foi dividido em duas partes: a API REST e o app Flutter.

### API REST (Node.js)

A API foi construída seguindo o padrão MVC com Express. Cada recurso tem seu próprio controller com a lógica de negócio, suas rotas e seu model Sequelize. A autenticação é feita via JWT — o token é gerado no login e validado em todas as rotas protegidas pelo middleware `verifyToken`.

O Sequelize gerencia as tabelas automaticamente via `db.sync({ alter: true })`, atualizando a estrutura do banco conforme os models evoluem sem perder os dados.

A integração com a RAWG retorna dados dos jogos e a integração com a IsThereAnyDeal busca preços em tempo real filtrando apenas as lojas Steam, Epic Games e Nuuvem no Brasil.

### App Flutter

O Flutter segue o padrão Provider com ViewModels e Services:

- **Service** — Responsável por fazer as requisições HTTP para a API e APIs externas
- **ViewModel** — Gerencia o estado da tela, chama os services e notifica as pages via `notifyListeners()`
- **Page** — Apenas exibe os dados e chama os métodos do ViewModel via `context.watch` e `context.read`

O token JWT é salvo localmente com SharedPreferences e enviado no header de todas as requisições autenticadas.

## ⚙️ Variáveis de ambiente

Cria um arquivo `.env` dentro da pasta `gamelog_api` com o seguinte conteúdo:

```env
DB_HOST=localhost
DB_USER=root
DB_PASS=
DB_NAME=gamelog
JWT_SECRET=gamelog_secret_123
```

> ⚠️ O arquivo `.env` não é commitado no repositório por segurança. Crie-o manualmente antes de rodar a API.

## ⚙️ Como rodar o projeto

### Pré-requisitos
- Node.js instalado
- Flutter instalado
- MySQL rodando localmente
- Banco de dados `gamelog` criado no MySQL

### API
```bash
cd gamelog_api
npm install
node server.js
```

### Flutter
```bash
cd gamelog
flutter pub get
flutter run -d chrome
```

## 🗄️ Banco de dados

O projeto usa MySQL local com duas tabelas principais criadas automaticamente pelo Sequelize:

- **usuarios** — id, nome, email, senha, foto_perfil, foto_capa
- **games** — id, rawg_id, nome, capa, nota, genero, status, preco, nota_pessoal, user_id

## 👨‍💻 Desenvolvido por

**Miguel** — UNIFEOB — Disciplina de Desenvolvimento Mobile
