from django.contrib import admin
from django.contrib.auth.admin import UserAdmin
from .models import CustomUser, Appointment, Reminder, ImportLog, AccessLog

@admin.register(CustomUser)
class CustomUserAdmin(UserAdmin):
    list_display = ('username', 'email', 'user_type', 'phone_number', 'is_active', 'created_at')
    list_filter = ('user_type', 'is_active', 'created_at')
    search_fields = ('username', 'email', 'phone_number')
    
    fieldsets = UserAdmin.fieldsets + (
        ('Informations supplémentaires', {
            'fields': ('user_type', 'phone_number', 'language')
        }),
    )

@admin.register(Appointment)
class AppointmentAdmin(admin.ModelAdmin):
    list_display = ('patient_name', 'vaccine_type', 'appointment_date', 'status', 'created_by', 'created_at')
    list_filter = ('status', 'vaccine_type', 'appointment_date', 'created_at')
    search_fields = ('patient_name', 'vaccine_type')
    date_hierarchy = 'appointment_date'
    
    def get_queryset(self, request):
        qs = super().get_queryset(request)
        if request.user.user_type == 'patient':
            return qs.filter(patient=request.user)
        return qs

@admin.register(Reminder)
class ReminderAdmin(admin.ModelAdmin):
    list_display = ('appointment', 'type', 'status', 'scheduled_date', 'sent_date', 'created_at')
    list_filter = ('type', 'status', 'language', 'created_at')
    search_fields = ('appointment__patient_name', 'phone_number')
    date_hierarchy = 'scheduled_date'

@admin.register(ImportLog)
class ImportLogAdmin(admin.ModelAdmin):
    list_display = ('filename', 'status', 'total_records', 'processed_records', 'failed_records', 'created_by', 'created_at')
    list_filter = ('status', 'created_at')
    search_fields = ('filename', 'created_by__username')
    readonly_fields = ('created_at', 'completed_at')

@admin.register(AccessLog)
class AccessLogAdmin(admin.ModelAdmin):
    list_display = ('user', 'action', 'resource', 'ip_address', 'timestamp')
    list_filter = ('action', 'timestamp')
    search_fields = ('user__username', 'resource', 'ip_address')
    date_hierarchy = 'timestamp'
    readonly_fields = ('timestamp',)
