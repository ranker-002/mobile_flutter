from rest_framework import serializers
from django.contrib.auth import get_user_model
from django.contrib.auth.password_validation import validate_password
from .models import Appointment, Reminder, ImportLog, AccessLog

User = get_user_model()

class UserSerializer(serializers.ModelSerializer):
    class Meta:
        model = User
        fields = ('id', 'username', 'email', 'user_type', 'phone_number', 'language', 'created_at')
        read_only_fields = ('id', 'created_at')

class UserRegistrationSerializer(serializers.ModelSerializer):
    password = serializers.CharField(write_only=True, min_length=4)  # Validation plus simple
    password_confirm = serializers.CharField(write_only=True, required=False)  # Optionnel
    email = serializers.EmailField(required=False)  # Email optionnel
    
    class Meta:
        model = User
        fields = ('username', 'email', 'password', 'password_confirm', 'user_type', 'phone_number', 'language')
    
    def validate(self, attrs):
        # Si password_confirm est fourni, vérifier qu'il correspond
        if 'password_confirm' in attrs and attrs.get('password') != attrs.get('password_confirm'):
            raise serializers.ValidationError("Les mots de passe ne correspondent pas.")
        
        # Gérer le champ role/user_type (compatibilité)
        if 'role' in attrs and 'user_type' not in attrs:
            attrs['user_type'] = attrs.pop('role')
        
        # Générer un email par défaut si non fourni
        if not attrs.get('email'):
            attrs['email'] = f"{attrs['username']}@vaccinrappel.local"
        
        return attrs
    
    def create(self, validated_data):
        # Supprimer password_confirm s'il existe
        validated_data.pop('password_confirm', None)
        user = User.objects.create_user(**validated_data)
        return user

class AppointmentSerializer(serializers.ModelSerializer):
    patient_username = serializers.CharField(source='patient.username', read_only=True)
    created_by_username = serializers.CharField(source='created_by.username', read_only=True)
    
    class Meta:
        model = Appointment
        fields = '__all__'
        read_only_fields = ('id', 'created_at', 'updated_at', 'created_by')

class ReminderSerializer(serializers.ModelSerializer):
    appointment_patient_name = serializers.CharField(source='appointment.patient_name', read_only=True)
    appointment_date = serializers.DateTimeField(source='appointment.appointment_date', read_only=True)
    
    class Meta:
        model = Reminder
        fields = '__all__'
        read_only_fields = ('id', 'created_at', 'sent_date')

class ImportLogSerializer(serializers.ModelSerializer):
    created_by_username = serializers.CharField(source='created_by.username', read_only=True)
    
    class Meta:
        model = ImportLog
        fields = '__all__'
        read_only_fields = ('id', 'created_at', 'completed_at', 'created_by')

class DashboardStatsSerializer(serializers.Serializer):
    planned_vaccinations = serializers.IntegerField()
    completed_vaccinations = serializers.IntegerField()
    response_rate = serializers.FloatField()
    unreachable_patients = serializers.IntegerField()
    recent_reminders = ReminderSerializer(many=True)

class LoginSerializer(serializers.Serializer):
    username = serializers.CharField()
    password = serializers.CharField()