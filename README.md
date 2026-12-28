# Énergie mondiale

Consommation d'énergie dans le monde de 1990 à 2022 : sources dominantes, évolution par région et poids des renouvelables. Un rapport et un tableau de bord interactif.

📄 [Rapport](rapport.pdf) · 💻 [Code de l'application](ui.R)

<img src="images/tableau_de_bord.png" width="90%" alt="Vue d'ensemble du tableau de bord">

## Résultats

| Indicateur | 2022 |
| --- | --- |
| Consommation mondiale | 169 062 TWh |
| Énergies fossiles | 82,6 % |
| Renouvelables | 13,5 %, soit +4,5 points en dix ans |
| Croissance de l'Asie depuis 1990 | +254 % |

L'Asie explique 89 % de la hausse mondiale. L'Amérique du Sud est la région la plus renouvelable (36 %), l'Afrique la plus dépendante des fossiles (91 %).

<img src="images/part_renouvelables_regions.png" width="80%" alt="Répartition des sources d'énergie par région en 2022">

## Démarche

1. Nettoyage des données et séparation des pays et des zones agrégées
2. Calcul des indicateurs mondiaux et régionaux
3. Visualisation : sources, régions, richesse et renouvelables
4. Tableau de bord Shiny filtrable par année et par région

## Recommandations

- Agir d'abord en Asie, où le charbon fournit 40 % de l'énergie
- Accélérer le solaire et l'éolien au-delà de la hausse de la demande
- Développer l'accès à l'énergie en Afrique par les renouvelables
- Adapter les objectifs au niveau de vie des pays

## Lancer l'application

```r
install.packages(c("tidyverse", "shiny", "shinydashboard", "plotly", "DT"))
shiny::runApp()
```

## Outils

R · tidyverse · ggplot2 · Plotly · Shiny · LaTeX

## Auteurs

KANTE Vazoumana · OULOBO Elmas Trésor  
Master 1 Data Science & IA, Université Félix Houphouët-Boigny

Données : [Our World in Data](https://github.com/owid/energy-data)
