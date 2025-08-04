from django.urls import path
from rest_framework_simplejwt.views import TokenRefreshView
from .views import (
    LoginView, RegisterView, UserProfileView,
    AppointmentListCreateView, AppointmentDetailView,
    ReminderListCreateView, ReminderDetailView, SendReminderView, BulkSendRemindersView,
    DashboardStatsView, ImportDataView, ImportPreviewView
)

urlpatterns = [
    # Authentication
    path('token/', LoginView.as_view(), name='token_obtain_pair'),
    path('token/refresh/', TokenRefreshView.as_view(), name='token_refresh'),
    path('register/', RegisterView.as_view(), name='register'),
    path('profile/', UserProfileView.as_view(), name='user_profile'),
    
    # Appointments
    path('appointments/', AppointmentListCreateView.as_view(), name='appointments'),
    path('appointments/<int:pk>/', AppointmentDetailView.as_view(), name='appointment_detail'),
    
    # Reminders
    path('reminders/', ReminderListCreateView.as_view(), name='reminders'),
    path('reminders/<int:pk>/', ReminderDetailView.as_view(), name='reminder_detail'),
    path('reminders/<int:reminder_id>/send/', SendReminderView.as_view(), name='send_reminder'),
    path('reminders/bulk-send/', BulkSendRemindersView.as_view(), name='bulk_send_reminders'),
    
    # Dashboard
    path('dashboard/stats/', DashboardStatsView.as_view(), name='dashboard_stats'),
    
    # Import
    path('import/', ImportDataView.as_view(), name='import_data'),
    path('import/preview/', ImportPreviewView.as_view(), name='import_preview'),
]