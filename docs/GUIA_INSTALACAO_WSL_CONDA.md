# Guia Completo de Instalação (WSL + Conda) e Uso do Template

Este guia foi escrito para quem **nunca usou terminal de comando** (ou prefere evitar ao máximo) e precisa rodar o pipeline de docking molecular no Windows de forma rápida, segura e sem erros.

Você só precisa fazer a instalação **uma única vez**. Depois disso, cada novo docking será executado com **apenas 1 comando**.

---

## 1. O que é o WSL e por que precisamos dele?

Ferramentas científicas como **AutoDock Vina**, **OpenBabel** e **Meeko** funcionam nativamente em **Linux**. O **WSL (Windows Subsystem for Linux)** permite rodar um Linux Ubuntu oficial *dentro* do Windows, sem precisar formatar o computador nem instalar máquina virtual pesada.

---

## 2. Instalando o WSL e o Ubuntu no Windows

1. Clique no menu **Iniciar** do Windows, digite **`PowerShell`**, clique com o botão direito em **Windows PowerShell** e escolha **Executar como Administrador**.
2. Copie e cole o comando abaixo e aperte **Enter**:

```powershell
wsl --install
```

3. Aguarde o download terminar e **reinicie o computador** quando solicitado.
4. Após reiniciar, uma janela preta do **Ubuntu** abrirá sozinha pedindo para você criar um **usuário** e uma **senha** (dica: ao digitar a senha, nada aparece na tela — isso é normal no Linux, apenas digite e aperte **Enter**).

> [!TIP]
> Da próxima vez que quiser abrir o terminal, basta procurar por **Ubuntu** no menu Iniciar do Windows.

---

## 3. Atualizando o Ubuntu e Instalando Utilitários Básicos

Com o terminal do **Ubuntu** aberto, copie e cole este comando e aperte **Enter** (digite sua senha se pedir):

```bash
sudo apt update && sudo apt install -y git curl wget dos2unix
```

---

## 4. Instalando o Miniconda (Gerenciador de Pacotes Científicos)

O **Conda / Miniconda** cria uma "caixinha isolada" (chamada *ambiente*) com todos os programas de química e bioinformática já compatíveis entre si.

No terminal do Ubuntu, execute os 3 comandos abaixo (um de cada vez):

```bash
# 1. Baixar o instalador do Miniconda para Linux
wget https://repo.anaconda.com/miniconda/Miniconda3-latest-Linux-x86_64.sh -O ~/miniconda.sh

# 2. Instalar de forma automática
bash ~/miniconda.sh -b -p ~/miniconda3

# 3. Ativar o Conda no seu terminal
~/miniconda3/bin/conda init bash
source ~/.bashrc
```

Se aparecer `(base)` no início da linha do terminal, o Conda foi instalado com sucesso!

---

## 5. Baixando o Projeto e Criando o Ambiente `docking_vina`

Agora vamos baixar o template do GitHub e criar o ambiente com **um único comando** usando o arquivo `environment.yml`:

```bash
# Entrar na sua pasta inicial do Ubuntu
cd ~

# Baixar o repositório
git clone https://github.com/guilherme-silva-accioli/Docking_vina.git
cd Docking_vina

# Criar o ambiente com todas as dependências (Python 3.10, Vina, Meeko, RDKit, OpenBabel, ProDy)
conda env create -f environment.yml
```

*(Esse passo pode levar alguns minutos na primeira vez, pois baixa todas as bibliotecas científicas.)*

Depois que terminar, **ative o ambiente** e dê permissão de execução aos scripts:

```bash
conda activate docking_vina
chmod +x scripts/*.sh scripts/*.py
```

---

## 6. Testando se Tudo Está Pronto

Rode o script de verificação automática:

```bash
./scripts/check_environment.sh
```

Se aparecer `[✓] Tudo pronto!`, seu computador está 100% configurado!

### Ferramentas Opcionais (Recomendadas)
- **UCSF ChimeraX:** Usado para remover solventes da proteína e extrair o ligante nativo automaticamente. Se não tiver instalado, você pode preparar o arquivo `protein_clean.pdb` manualmente no Discovery Studio e colocá-lo em `targets/<ALVO>/receptor/prepared/protein_clean.pdb`.
- **R / ggplot2:** Necessário apenas se você quiser gerar o gráfico *Heatmap* multi-alvo (`./scripts/08_plot_heatmap.sh`). Para instalar no Ubuntu:
  ```bash
  sudo apt install -y r-base
  Rscript -e "install.packages(c('ggplot2', 'reshape2', 'dplyr'), repos='https://cloud.r-project.org')"
  ```

---

## 7. Como Usar o Template para Qualquer Novo Docking (3 Passos)

Sempre que abrir o Ubuntu para rodar um docking novo, lembre-se apenas de ativar o ambiente:

```bash
cd ~/Docking_vina
conda activate docking_vina
```

### Passo 1: Copiar o modelo de configuração
```bash
cp configs/template.env configs/MEU_ALVO.env
```

### Passo 2: Preencher os 4 dados principais
Abra o arquivo com um editor simples (`nano configs/MEU_ALVO.env` ou edite direto pelo Bloco de Notas / VS Code no Windows) e ajuste:
- `TARGET="MEU_ALVO"` (nome do projeto, sem espaços)
- `PDB_ID="1M17"` (código de 4 letras da proteína no RCSB PDB)
- `NATIVE_LIG="AQ4"` (código de 3 letras do ligante nativo no cristal — ou deixe `""` vazio para fazer **Blind Docking** na proteína inteira)
- Coloque seus InChIKeys (um por linha) em `inputs/inchikeys/MEU_ALVO.txt`

*(Dica: já deixamos um arquivo `inputs/inchikeys/EXEMPLO.txt` pronto se quiser testar!)*

### Passo 3: Executar tudo com 1 comando
```bash
./scripts/run_all.sh MEU_ALVO
```

Pronto! O script faz todo o trabalho sozinho e salva os resultados em `targets/MEU_ALVO/results/summary/docking_affinities.csv`.

---

## 8. Solução Rápida de Erros Comuns

| Problema | Causa | Como resolver |
| :--- | :--- | :--- |
| `vina: command not found` | Esqueceu de ativar o ambiente Conda | Rode `conda activate docking_vina` |
| `Permission denied` ao rodar `.sh` | Scripts sem permissão de execução | Rode `chmod +x scripts/*.sh scripts/*.py` |
| Erro com `\r` ou `$'\r': command not found` | Arquivo `.env` ou `.txt` editado no Bloco de Notas do Windows | Rode `dos2unix configs/*.env inputs/inchikeys/*.txt` |
