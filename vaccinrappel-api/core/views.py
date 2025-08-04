from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework import status, generics
from rest_framework_simplejwt.views import TokenObtainPairView
from rest_framework.permissions import IsAuthenticated, AllowAny
from rest_framework.parsers import MultiPartParser, FormParser
from django.contrib.auth import get_user_model
from django.db.models import Count, Q
from django.utils import timezone
from datetime import timedelta
import csv
import io
import json

from .serializers import (
    UserSerializer, UserRegistrationSerializer, AppointmentSerializer, 
    ReminderSerializer, ImportLogSerializer, DashboardStatsSerializer, LoginSerializer
)
from .models import Appointment, Reminder, ImportLog, AccessLog

User = get_user_model()

class RegisterView(APIView):
    permission_classes = [AllowAny]
    
    def post(self, request):
        print(f"📝 Données reçues pour inscription: {request.data}")  # Debug
        
        serializer = UserRegistrationSerializer(data=request.data)
        if serializer.is_valid():
            try:
                user = serializer.save()
                print(f"✅ Utilisateur créé: {user.username}")  # Debug
                return Response({
                    'message': 'Utilisateur créé avec succès',
                    'user': UserSerializer(user).data
                }, status=status.HTTP_201_CREATED)
            except Exception as e:
                print(f"❌ Erreur lors de la création: {e}")  # Debug
                return Response({
                    'error': 'Erreur lors de la création de l\'utilisateur',
                    'details': str(e)
                }, status=status.HTTP_500_INTERNAL_SERVER_ERROR)
        else:
            print(f"❌ Erreurs de validation: {serializer.errors}")  # Debug
            return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)

class LoginView(TokenObtainPairView):
    pass  # Utilise le serializer par défaut de TokenObtainPairView

class UserProfileView(APIView):
    permission_classes = [IsAuthenticated]
    
    def get(self, request):
        serializer = UserSerializer(request.user)
        return Response(serializer.data)
    
    def put(self, request):
        serializer = UserSerializer(request.user, data=request.data, partial=True)
        if serializer.is_valid():
            serializer.save()
            return Response(serializer.data)
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)

class AppointmentListCreateView(generics.ListCreateAPIView):
    serializer_class = AppointmentSerializer
    permission_classes = [IsAuthenticated]
    
    def get_queryset(self):
        user = self.request.user
        if user.user_type == 'patient':
            return Appointment.objects.filter(patient=user)
        else:
            return Appointment.objects.all()
    
    def perform_create(self, serializer):
        serializer.save(created_by=self.request.user)

class AppointmentDetailView(generics.RetrieveUpdateDestroyAPIView):
    serializer_class = AppointmentSerializer
    permission_classes = [IsAuthenticated]
    
    def get_queryset(self):
        user = self.request.user
        if user.user_type == 'patient':
            return Appointment.objects.filter(patient=user)
        else:
            return Appointment.objects.all()

class ReminderListCreateView(generics.ListCreateAPIView):
    serializer_class = ReminderSerializer
    permission_classes = [IsAuthenticated]
    
    def get_queryset(self):
        return Reminder.objects.all().order_by('-created_at')

class ReminderDetailView(generics.RetrieveUpdateDestroyAPIView):
    serializer_class = ReminderSerializer
    permission_classes = [IsAuthenticated]
    queryset = Reminder.objects.all()

class SendReminderView(APIView):
    permission_classes = [IsAuthenticated]
    
    def post(self, request, reminder_id):
        try:
            reminder = Reminder.objects.get(id=reminder_id)
            # Simuler l'envoi du rappel
            reminder.status = 'sent'
            reminder.sent_date = timezone.now()
            reminder.save()
            
            return Response({
                'message': f'Rappel {reminder.type} envoyé avec succès',
                'reminder': ReminderSerializer(reminder).data
            })
        except Reminder.DoesNotExist:
            return Response({'error': 'Rappel non trouvé'}, status=status.HTTP_404_NOT_FOUND)

class BulkSendRemindersView(APIView):
    permission_classes = [IsAuthenticated]
    
    def post(self, request):
        reminder_type = request.data.get('type', 'sms')
        pending_reminders = Reminder.objects.filter(
            status='pending',
            type=reminder_type,
            scheduled_date__lte=timezone.now()
        )
        
        count = 0
        for reminder in pending_reminders:
            # Simuler l'envoi
            reminder.status = 'sent'
            reminder.sent_date = timezone.now()
            reminder.save()
            count += 1
        
        return Response({
            'message': f'{count} rappels {reminder_type} envoyés en masse',
            'count': count
        })

class DashboardStatsView(APIView):
    permission_classes = [IsAuthenticated]
    
    def get(self, request):
        # Calculer les statistiques
        total_appointments = Appointment.objects.count()
        completed_appointments = Appointment.objects.filter(status='completed').count()
        scheduled_appointments = Appointment.objects.filter(status='scheduled').count()
        
        # Calculer le taux de réponse (approximatif)
        total_reminders = Reminder.objects.count()
        sent_reminders = Reminder.objects.filter(status='sent').count()
        response_rate = (sent_reminders / total_reminders * 100) if total_reminders > 0 else 0
        
        # Patients injoignables (rappels échoués)
        unreachable_patients = Reminder.objects.filter(status='failed').count()
        
        # Rappels récents
        recent_reminders = Reminder.objects.all()[:5]
        
        stats = {
            'planned_vaccinations': scheduled_appointments,
            'completed_vaccinations': completed_appointments,
            'response_rate': round(response_rate, 1),
            'unreachable_patients': unreachable_patients,
            'recent_reminders': ReminderSerializer(recent_reminders, many=True).data
        }
        
        return Response(stats)

class ImportDataView(APIView):
    permission_classes = [IsAuthenticated]
    parser_classes = [MultiPartParser, FormParser]
    
    def post(self, request):
        file = request.FILES.get('file')
        column_mapping = json.loads(request.data.get('column_mapping', '{}'))
        
        if not file:
            return Response({'error': 'Aucun fichier fourni'}, status=status.HTTP_400_BAD_REQUEST)
        
        # Créer un log d'importation
        import_log = ImportLog.objects.create(
            filename=file.name,
            created_by=request.user,
            status='processing'
        )
        
        try:
            # Lire le fichier CSV
            decoded_file = file.read().decode('utf-8')
            csv_data = csv.DictReader(io.StringIO(decoded_file))
            
            created_count = 0
            error_count = 0
            
            for row in csv_data:
                try:
                    # Mapper les colonnes selon le mapping fourni
                    appointment_data = {}
                    for csv_column, model_field in column_mapping.items():
                        if csv_column in row and model_field:
                            appointment_data[model_field] = row[csv_column]
                    
                    # Créer le rendez-vous
                    if 'patient_name' in appointment_data and 'appointment_date' in appointment_data:
                        # Convertir la date si nécessaire
                        from datetime import datetime
                        if isinstance(appointment_data['appointment_date'], str):
                            appointment_data['appointment_date'] = datetime.strptime(
                                appointment_data['appointment_date'], '%Y-%m-%d'
                            )
                        
                        appointment_data['created_by'] = request.user
                        Appointment.objects.create(**appointment_data)
                        created_count += 1
                    else:
                        error_count += 1
                        
                except Exception as e:
                    error_count += 1
                    continue
            
            # Mettre à jour le log
            import_log.status = 'completed'
            import_log.processed_records = created_count
            import_log.failed_records = error_count
            import_log.total_records = created_count + error_count
            import_log.completed_at = timezone.now()
            import_log.save()
            
            return Response({
                'message': 'Importation terminée',
                'created': created_count,
                'errors': error_count,
                'import_log': ImportLogSerializer(import_log).data
            })
            
        except Exception as e:
            import_log.status = 'failed'
            import_log.error_message = str(e)
            import_log.save()
            
            return Response({
                'error': 'Erreur lors de l\'importation',
                'details': str(e)
            }, status=status.HTTP_500_INTERNAL_SERVER_ERROR)

class ImportPreviewView(APIView):
    permission_classes = [IsAuthenticated]
    parser_classes = [MultiPartParser, FormParser]
    
    def post(self, request):
        file = request.FILES.get('file')
        
        if not file:
            return Response({'error': 'Aucun fichier fourni'}, status=status.HTTP_400_BAD_REQUEST)
        
        try:
            # Lire les premières lignes du fichier CSV
            decoded_file = file.read().decode('utf-8')
            csv_data = csv.DictReader(io.StringIO(decoded_file))
            
            preview_data = []
            for i, row in enumerate(csv_data):
                if i >= 5:  # Limiter à 5 lignes pour l'aperçu
                    break
                preview_data.append(dict(row))
            
            return Response({
                'preview': preview_data,
                'columns': list(preview_data[0].keys()) if preview_data else []
            })
            
        except Exception as e:
            return Response({
                'error': 'Erreur lors de la lecture du fichier',
                'details': str(e)
            }, status=status.HTTP_400_BAD_REQUEST)

# Middleware pour logger les accès
class AccessLogMiddleware:
    def __init__(self, get_response):
        self.get_response = get_response

    def __call__(self, request):
        response = self.get_response(request)
        
        # Logger les accès authentifiés
        if hasattr(request, 'user') and request.user.is_authenticated:
            try:
                AccessLog.objects.create(
                    user=request.user,
                    action=request.method,
                    resource=request.path,
                    ip_address=self.get_client_ip(request),
                    user_agent=request.META.get('HTTP_USER_AGENT', '')
                )
            except:
                pass  # Ignorer les erreurs de logging
        
        return response
    
    def get_client_ip(self, request):
        x_forwarded_for = request.META.get('HTTP_X_FORWARDED_FOR')
        if x_forwarded_for:
            ip = x_forwarded_for.split(',')[0]
        else:
            ip = request.META.get('REMOTE_ADDR')
        return ip