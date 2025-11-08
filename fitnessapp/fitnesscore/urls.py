from django.urls import path
from django.conf import settings
from django.conf.urls.static import static



from .views import (
    register_view,
    RequestPasswordResetView,
    ConfirmPasswordResetView,
    google_login,
    ProfileView,
    DeleteProfilePictureView,  # ✅ Import this if not done already
)

from rest_framework_simplejwt.views import TokenObtainPairView, TokenRefreshView

urlpatterns = [
    path('register/', register_view, name='register'), 
    path('token/', TokenObtainPairView.as_view(), name='token_obtain_pair'),
    path('token/refresh/', TokenRefreshView.as_view(), name='token_refresh'),
    path('forgot-password/', RequestPasswordResetView.as_view(), name='forgot-password'),
    path('reset-password/<uidb64>/<token>/', ConfirmPasswordResetView.as_view(), name='reset-password'),
    path('google-login/', google_login),
    path('profile/', ProfileView.as_view(), name='user-profile'),
    path('profile-picture/', DeleteProfilePictureView.as_view(), name='delete-profile-picture'),  # ✅ Added
]

# ✅ Serve media files during development
if settings.DEBUG:
    urlpatterns += static(settings.MEDIA_URL, document_root=settings.MEDIA_ROOT)
