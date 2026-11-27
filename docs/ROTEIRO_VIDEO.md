# Roteiro de Vídeo — Pipeline Automatizado de Docking Molecular (Template)

- **Duração alvo:** 3 a 5 minutos (ritmo flexível)
- **Proporção de conteúdo:** ~70% tutorial prático (instalação e uso do template) / ~30% explicação do método
- **Apoio visual:** Slides em `docs/slides/apresentacao_docking.pptx` + gravação de tela do terminal (Ubuntu/WSL)

---

## ⏱️ 0:00 – 0:30 | Abertura e Gancho (Slides 1–3)

| Tempo | Visual / Tela | Fala (Narração) |
| :--- | :--- | :--- |
| **0:00 – 0:15** | **Slide 1 (Capa)** e **Slide 2 (O Desafio)** | "Se você trabalha com pesquisa ou triagem de fármacos, já deve ter desistido — ou sofrido muito — tentando rodar um docking molecular no terminal. São vários programas diferentes, comandos difíceis e erros de arquivo o tempo todo." |
| **0:15 – 0:30** | **Slide 3 (A Proposta)** | "Pensando nisso, eu criei um **template automatizado** para o AutoDock Vina. Você preenche um único arquivo simples, roda **um comando** e o programa faz todo o trabalho pesado sozinho. Neste vídeo rápido, vou te mostrar como o método funciona e como rodar no seu computador passo a passo." |

---

## 🔬 0:30 – 1:45 | Como o Método Funciona — 30% (Slides 4–6)

| Tempo | Visual / Tela | Fala (Narração) |
| :--- | :--- | :--- |
| **0:30 – 0:55** | **Slide 4 (Visão Geral das 7 Etapas)** | "Por baixo dos panos, o pipeline automatiza 7 etapas científicas: você entrega o código da proteína no PDB e uma lista de moléculas em InChIKey. A partir daí, ele baixa tudo da internet, prepara a proteína e os ligantes, define a região de busca e roda o AutoDock Vina." |
| **0:55 – 1:20** | **Slide 5 (Preparo Químico)** | "Um detalhe importante é o rigor químico: para a proteína, usamos o **Meeko** para limpar a estrutura e manter cofatores se necessário. Já os ligantes são baixados em 3D do PubChem e protonados em **pH fisiológico 7,4** com o OpenBabel, passando ainda por uma correção automática de valência em Python com o RDKit para evitar erros." |
| **1:20 – 1:45** | **Slide 6 (Grid Box e Redocking)** | "E onde a molécula vai encaixar? Se você informar o ligante nativo da proteína, o script faz um **redocking** automático e calcula o **RMSD** — validando se o método acerta a posição real do cristal (idealmente abaixo de 2 Ångströms). Se não houver ligante nativo, ele ativa o **Blind Docking**, buscando na proteína inteira." |

---

## 💻 1:45 – 4:00 | Tutorial Prático na Tela — 70% (Slides 7–9 + Terminal)

| Tempo | Visual / Tela | Fala (Narração) |
| :--- | :--- | :--- |
| **1:45 – 2:25** | **Slide 7 (Preparando o Ambiente)** + Tela rápida do guia no GitHub | "Vamos para a prática! Se você usa Windows e não tem costume com Linux, sem problemas: no repositório deixei um **Guia Passo a Passo** completo. Você instala o **WSL** com um comando no PowerShell (`wsl --install`), instala o **Miniconda**, clona o projeto e cria todo o ambiente de uma vez só com `conda env create -f environment.yml`." |
| **2:25 – 2:45** | **Tela do Terminal:** `conda activate docking_vina` e `./scripts/check_environment.sh` | "Depois de ativar o ambiente com `conda activate docking_vina`, basta rodar `./scripts/check_environment.sh`. Ele confere automaticamente se Vina, Meeko, OpenBabel e RDKit estão prontos — sem você precisar adivinhar nada." |
| **2:45 – 3:25** | **Slide 8 (Configurando o Template)** + Editor mostrando `configs/template.env` e `inputs/inchikeys/EXEMPLO.txt` | "Para rodar um novo docking, você não mexe em código! Só copia o arquivo modelo: `cp configs/template.env configs/MEU_ALVO.env`. Dentro dele, você preenche apenas o nome do alvo, o código PDB da proteína, o código de 3 letras do ligante nativo — ou deixa vazio para Blind Docking — e coloca os InChIKeys das suas moléculas na pasta `inputs/inchikeys/`." |
| **3:25 – 4:00** | **Slide 9 (1 Comando)** + Terminal rodando `./scripts/run_all.sh EXEMPLO` | "Tudo preenchido? Agora é literalmente um comando: `./scripts/run_all.sh EXEMPLO`. Olha só no terminal: ele cria as pastas, baixa o PDB, prepara o receptor, faz o redocking, baixa os ligantes do PubChem, protona em pH 7,4 e executa a triagem no Vina automaticamente." |

---

## 📊 4:00 – 4:45 | Resultados e Encerramento (Slides 10–11 + Arquivos)

| Tempo | Visual / Tela | Fala (Narração) |
| :--- | :--- | :--- |
| **4:00 – 4:25** | **Slide 10 (Resultados)** + Abrindo `docking_affinities.csv` e exemplo de Heatmap | "Quando termina, você encontra tudo organizado na pasta `targets/<ALVO>/results/`. O arquivo `docking_affinities.csv` já traz o ranking das moléculas em **kcal/mol** — lembrando que quanto mais negativo o valor, melhor a afinidade prevista. E se você testar vários alvos, o script em R ainda gera um **Heatmap** pronto para publicação." |
| **4:25 – 4:45** | **Slide 11 (Encerramento)** | "O link do repositório com o template, o arquivo `environment.yml` e o guia completo de WSL está aqui na descrição. Se esse projeto te ajudou a perder o medo do terminal, deixa um like e compartilha com quem precisa rodar docking sem dor de cabeça. Até o próximo vídeo!" |
