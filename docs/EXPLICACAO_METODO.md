# Explicação do Método

## Entrada

- **Receptor:** Código `PDB_ID` do RCSB PDB e, opcionalmente, ligante nativo (`NATIVE_LIG`) e cofatores (`COFACTOR_RES`).
- **Ligantes:** Lista de `InChIKeys` em `inputs/inchikeys/<ALVO>.txt`.
- **Configuração:** Arquivo `configs/<ALVO>.env`.

## Fluxo do Pipeline

```mermaid
flowchart TD
    A["Configuração (.env + InChIKeys)"] --> B["Download do Receptor (RCSB PDB)"]
    B --> C{"Possui cofator?"}
    C -->|"Não"| D["Preparo do Receptor (Meeko -> PDBQT)"]
    C -->|"Sim"| E["Preparo com Cofatores (Meeko + Templates)"]
    D --> F{"Sítio-Específico ou Blind?"}
    E --> F
    F -->|"Ligante Nativo"| G["Redocking (RMSD) + Grid Box"]
    F -->|"Sem Ligante"| H["Blind Docking (Proteína Inteira)"]
    A --> I["Download 3D dos Ligantes (PubChem)"]
    I --> J["Protonação pH 7.4 (OpenBabel) + Sanitização (RDKit) + PDBQT"]
    G --> K["AutoDock Vina"]
    H --> K
    J --> K
    K --> L["CSV (kcal/mol) + Poses 3D + Heatmap (R)"]
```

## Saída

- `targets/<ALVO>/results/summary/docking_affinities.csv`: Ranking de afinidade (`kcal/mol`, quanto mais negativo, maior a afinidade prevista).
- `targets/<ALVO>/results/poses/*_out.pdbqt`: Poses 3D geradas pelo Vina.
- `targets/<ALVO>/redocking/results/`: Validação do sítio ativo por Redocking (referência: `RMSD <= 2.0 Å`).
- `analysis/heatmap/heatmap_docking.png`: Heatmap comparativo multi-alvo gerado via `./scripts/08_plot_heatmap.sh`.
