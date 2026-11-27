# Síntese e Explicação do Método — Pipeline Automatizado de Docking Molecular

## 🎯 Visão Geral em 30 Segundos

O **docking molecular** é uma técnica computacional usada para prever **como** e **com que força** uma molécula pequena (ligante/fármaco) se encaixa no sítio ativo de uma proteína-alvo (receptor).

Em um fluxo tradicional, o pesquisador precisa abrir vários programas diferentes, converter formatos de arquivo manualmente e digitar dezenas de comandos. Este projeto **automatiza todo o processo em 7 etapas encadeadas**:

- **O que entra:** Um código de proteína (**PDB ID**), uma lista de moléculas (**InChIKeys**) e um arquivo de configuração simples (`.env`).
- **O que o programa faz:** Baixa as estruturas, limpa a proteína, ajusta os hidrogênios dos ligantes para o pH do corpo humano (pH 7,4), valida a região de encaixe e simula as interações no **AutoDock Vina**.
- **O que sai:** Uma tabela ranqueada com a energia de afinidade ($\text{kcal/mol}$), os arquivos 3D das melhores poses e um mapa de calor (*Heatmap*) comparando múltiplos alvos.

---

## 🔄 Fluxograma do Método

```mermaid
flowchart TD
    accTitle: Fluxo do Pipeline Automatizado de Docking Molecular
    accDescr: Diagrama das 7 etapas automáticas desde a configuração em arquivo .env até os resultados em CSV e Heatmap.

    A["1. Configuração (.env + InChIKeys)"] --> B["2. Download da Proteína (RCSB PDB)"]
    B --> C{"Possui cofator?"}
    C -->|"Não"| D["3a. Preparo do Receptor (Meeko → PDBQT)"]
    C -->|"Sim"| E["3b. Preparo com Cofatores/Íons (Meeko + Templates)"]
    D --> F{"Sítio-Específico ou Blind?"}
    E --> F
    F -->|"Ligante Nativo"| G["4a. Redocking + Cálculo de RMSD + Grid Box"]
    F -->|"Sem Ligante / Blind"| H["4b. Grid Box na Proteína Inteira"]
    A --> I["5. Download 3D dos Ligantes (PubChem)"]
    I --> J["6. Protonação pH 7.4 (OpenBabel) + Sanitização (RDKit) + PDBQT"]
    G --> K["7. Triagem Molecular (AutoDock Vina)"]
    H --> K
    J --> K
    K --> L["Resultados: Poses 3D + docking_affinities.csv + Heatmap (R)"]
```

---

## 🔬 Como Cada Etapa Funciona Cientificamente

### Etapa 1 e 2 — Organização e Aquisição Estrutural
O pipeline cria uma estrutura padronizada de pastas em `targets/<ALVO>/` e consulta automaticamente o **RCSB Protein Data Bank** para baixar a estrutura cristalográfica da proteína escolhida (`PDB_ID`).

### Etapa 3 — Preparo do Receptor (Proteína)
Antes de simular o encaixe, a proteína precisa ser limpa: moléculas de água cristalográfica e artefatos de cristalização são removidos (via UCSF ChimeraX ou arquivo `protein_clean.pdb`). Em seguida, o **Meeko** adiciona hidrogênios polares e converte a proteína para o formato **PDBQT**, que armazena coordenadas 3D, cargas parciais e tipos de átomos do AutoDock.
- *Diferencial:* Caso o alvo possua cofatores essenciais ou íons metálicos (ex.: `GNP,MG` ou `HEM`), o módulo `04b_prepare_receptor_cofactor.sh` gera *templates* químicos específicos e preserva esses elementos no sítio ativo.

### Etapa 4 — Definição da Caixa de Busca (*Grid Box*) e Validação
O AutoDock Vina precisa saber **onde** procurar o encaixe na proteína. O pipeline oferece dois modos automáticos:
1. **Modo Sítio-Específico (Redocking):** O programa extrai o ligante cristalográfico original (`NATIVE_LIG`), calcula o centro geométrico do sítio ativo e executa um **redocking**. O **RMSD** (*Root-Mean-Square Deviation*) mede a distância entre a pose prevista e a posição real do cristal — valores de $\text{RMSD} \le 2{,}0\text{ \AA}$ validam que o protocolo reproduz o encaixe experimental com precisão.
2. **Modo *Blind Docking* (Docking Cego):** Quando não há ligante nativo conhecido (`NATIVE_LIG=""` ou `BLIND_DOCKING="true"`), o script calcula automaticamente uma caixa que engloba toda a proteína com margem de segurança (*padding*).

### Etapa 5 e 6 — Aquisição e Preparo Químico dos Ligantes
A partir dos identificadores **InChIKey**, o script baixa as conformações 3D diretamente da API do **PubChem**. Em seguida:
1. **Protonação fisiológica (pH 7,4):** O **OpenBabel** ajusta os estados de ionização das moléculas para simular o pH sanguíneo/celular.
2. **Correção automática de valência:** O módulo em Python `sanitize_charged_sdf.py` (**RDKit**) corrige anomalias de carga que o OpenBabel ocasionalmente gera em éteres/anéis conjugados, preservando 100% das cargas fisiológicas reais (carboxilatos, fenóis, aminas).
3. **Conversão PDBQT:** O **Meeko** identifica ligações rotacionáveis e gera os arquivos finais dos ligantes.

### Etapa 7 — Simulação no AutoDock Vina e Análise
O **AutoDock Vina** testa múltiplas conformações e orientações de cada ligante dentro da *Grid Box*, estimando a **energia livre de ligação ($\Delta G$) em $\text{kcal/mol}$**.
- **Como interpretar:** Quanto **mais negativo** o valor (ex.: `-9.5 kcal/mol` vs. `-5.2 kcal/mol`), maior é a afinidade prevista entre o ligante e o receptor.
- **Saídas:** Todas as poses ficam em `results/poses/`, os logs em `results/logs/` e o ranking consolidado em `results/summary/docking_affinities.csv`. Quando há múltiplos alvos, o script `08_plot_heatmap.sh` gera um *Heatmap* comparativo de alta resolução em R (`ggplot2`).
