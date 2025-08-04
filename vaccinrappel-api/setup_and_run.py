#!/usr/bin/env python3
"""
Script pour initialiser et démarrer le backend VaccinRappel
"""
import os
import sys
import subprocess
import django
from django.core.management import execute_from_command_line

def run_command(command, description):
    """Exécute une commande et affiche le résultat"""
    print(f"\n🔄 {description}...")
    try:
        result = subprocess.run(command, shell=True, check=True, capture_output=True, text=True)
        print(f"✅ {description} - Succès")
        if result.stdout:
            print(result.stdout)
        return True
    except subprocess.CalledProcessError as e:
        print(f"❌ {description} - Erreur")
        print(f"Erreur: {e.stderr}")
        return False

def main():
    print("🚀 Initialisation du backend VaccinRappel")
    print("=" * 50)
    
    # Vérifier si on est dans le bon répertoire
    if not os.path.exists('manage.py'):
        print("❌ Erreur: manage.py non trouvé. Assurez-vous d'être dans le répertoire vaccinrappel-api")
        sys.exit(1)
    
    # Configurer Django
    os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'config.settings')
    django.setup()
    
    # 1. Créer les migrations
    print("\n📝 Création des migrations...")
    execute_from_command_line(['manage.py', 'makemigrations'])
    
    # 2. Appliquer les migrations
    print("\n🗄️ Application des migrations...")
    execute_from_command_line(['manage.py', 'migrate'])
    
    # 3. Créer un superutilisateur si nécessaire
    print("\n👤 Création du superutilisateur...")
    try:
        from core.models import CustomUser
        if not CustomUser.objects.filter(is_superuser=True).exists():
            CustomUser.objects.create_superuser(
                username='admin',
                email='admin@vaccinrappel.com',
                password='admin123',
                user_type='admin'
            )
            print("✅ Superutilisateur créé (admin/admin123)")
        else:
            print("ℹ️ Superutilisateur déjà existant")
    except Exception as e:
        print(f"⚠️ Erreur lors de la création du superutilisateur: {e}")
    
    # 4. Créer des données de test
    print("\n📊 Création des données de test...")
    try:
        from core.models import CustomUser, Appointment, Reminder
        from datetime import datetime, timedelta
        
        # Créer des utilisateurs de test
        test_users = [
            {'username': 'agent1', 'user_type': 'agent', 'password': 'test123'},
            {'username': 'patient1', 'user_type': 'patient', 'password': 'test123'},
            {'username': 'patient2', 'user_type': 'patient', 'password': 'test123'},
        ]
        
        for user_data in test_users:
            if not CustomUser.objects.filter(username=user_data['username']).exists():
                CustomUser.objects.create_user(
                    username=user_data['username'],
                    email=f"{user_data['username']}@test.com",
                    password=user_data['password'],
                    user_type=user_data['user_type']
                )
                print(f"✅ Utilisateur de test créé: {user_data['username']}")
        
        # Créer des rendez-vous de test
        agent = CustomUser.objects.filter(user_type='agent').first()
        if agent and Appointment.objects.count() == 0:
            appointments_data = [
                {
                    'patient_name': 'Jean Dupont',
                    'vaccine_type': 'COVID-19',
                    'appointment_date': datetime.now() + timedelta(days=1),
                    'created_by': agent
                },
                {
                    'patient_name': 'Marie Martin',
                    'vaccine_type': 'Grippe',
                    'appointment_date': datetime.now() + timedelta(days=3),
                    'created_by': agent
                },
                {
                    'patient_name': 'Paul Durand',
                    'vaccine_type': 'Hépatite B',
                    'appointment_date': datetime.now() + timedelta(days=7),
                    'created_by': agent
                }
            ]
            
            for appt_data in appointments_data:
                appointment = Appointment.objects.create(**appt_data)
                
                # Créer un rappel pour chaque rendez-vous
                Reminder.objects.create(
                    appointment=appointment,
                    type='sms',
                    message=f"Rappel: Rendez-vous vaccination {appointment.vaccine_type} le {appointment.appointment_date.strftime('%d/%m/%Y')}",
                    scheduled_date=appointment.appointment_date - timedelta(days=1),
                    phone_number='+22890123456'
                )
            
            print(f"✅ {len(appointments_data)} rendez-vous de test créés")
        
    except Exception as e:
        print(f"⚠️ Erreur lors de la création des données de test: {e}")
    
    print("\n" + "=" * 50)
    print("🎉 Initialisation terminée !")
    print("\n📋 Informations importantes:")
    print("• URL API: http://localhost:8000/api/")
    print("• Admin Django: http://localhost:8000/admin/")
    print("• Superutilisateur: admin / admin123")
    print("• Utilisateurs de test: agent1, patient1, patient2 / test123")
    print("\n🚀 Démarrage du serveur...")
    
    # 5. Démarrer le serveur
    try:
        execute_from_command_line(['manage.py', 'runserver', '0.0.0.0:8000'])
    except KeyboardInterrupt:
        print("\n👋 Serveur arrêté")

if __name__ == '__main__':
    main()