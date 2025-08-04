#!/bin/bash

echo "🚀 Démarrage du backend VaccinRappel"
echo "=================================="

# Aller dans le répertoire de l'API
cd vaccinrappel-api

# Vérifier si l'environnement virtuel existe
if [ ! -d "venv" ]; then
    echo "📦 Création de l'environnement virtuel..."
    python3 -m venv venv
fi

# Activer l'environnement virtuel
echo "🔧 Activation de l'environnement virtuel..."
source venv/bin/activate

# Installer les dépendances
echo "📚 Installation des dépendances..."
pip install -r requirements.txt

# Exécuter le script de setup
echo "⚙️ Initialisation de la base de données..."
python setup_and_run.py