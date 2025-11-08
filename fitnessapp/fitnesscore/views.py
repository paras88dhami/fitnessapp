import json
from django.http import JsonResponse
from rest_framework import status
from rest_framework.response import Response
from rest_framework.decorators import api_view
from .serializers import RegisterSerializer
from django.contrib.auth.tokens import PasswordResetTokenGenerator
from django.utils.encoding import force_bytes, force_str
from django.utils.http import urlsafe_base64_encode, urlsafe_base64_decode
from django.contrib.auth.models import User
from django.core.mail import send_mail
from rest_framework.views import APIView
from django.views.decorators.csrf import csrf_exempt
from .models import Profile
from .serializers import ProfileSerializer
from rest_framework.permissions import IsAuthenticated
from rest_framework_simplejwt.tokens import RefreshToken

# ✅ Correct Google auth imports (leave this in)
from google.oauth2 import id_token
from google.auth.transport import requests


@api_view(['POST'])
def register_view(request):
    serializer = RegisterSerializer(data=request.data)
    if serializer.is_valid():
        serializer.save()
        return Response({'message': 'User registered successfully.'}, status=status.HTTP_201_CREATED)
    return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)


class RequestPasswordResetView(APIView):
    def post(self, request):
        email = request.data.get("email")
        try:
            user = User.objects.get(email=email)
            uid = urlsafe_base64_encode(force_bytes(user.pk))
            token = PasswordResetTokenGenerator().make_token(user)
            reset_url = f"http://localhost:3000/reset-password/{uid}/{token}"  # frontend URL

            send_mail(
                subject="Reset your password",
                message=f"Click here to reset your password: {reset_url}",
                from_email="admin@yourapp.com",
                recipient_list=[email],
            )
            return Response({"message": "Reset link sent!"}, status=status.HTTP_200_OK)
        except User.DoesNotExist:
            return Response({"message": "If email exists, reset link will be sent"}, status=status.HTTP_200_OK)


class ConfirmPasswordResetView(APIView):
    def post(self, request, uidb64, token):
        password = request.data.get("password")
        try:
            uid = force_str(urlsafe_base64_decode(uidb64))
            user = User.objects.get(pk=uid)
            if PasswordResetTokenGenerator().check_token(user, token):
                user.set_password(password)
                user.save()
                return Response({"message": "Password reset successful!"}, status=status.HTTP_200_OK)
            return Response({"error": "Invalid token!"}, status=status.HTTP_400_BAD_REQUEST)
        except Exception as e:
            return Response({"error": "Reset failed!"}, status=status.HTTP_400_BAD_REQUEST)


# @csrf_exempt
# def google_login(request):
#     if request.method == 'POST':
#         data = json.loads(request.body)
#         token = data.get('id_token')

#         # 🔧 DEBUG: Show token received from Flutter
#         print("🌐 Received id_token from Flutter:", token)

#         try:
#             idinfo = id_token.verify_oauth2_token(token, requests.Request())

#             # 🔧 DEBUG: Show successful verification
#             print("✅ Google token verified. User email:", idinfo.get("email"))

#             email = idinfo['email']
#             name = idinfo.get('name', '')
#             username = email.split('@')[0]

#             user, created = User.objects.get_or_create(email=email, defaults={
#                 'username': username,
#                 'first_name': name,
#             })

#             return JsonResponse({'status': 'success', 'email': user.email})

#         except ValueError as e:
#             # 🔧 DEBUG: Token failed verification
#             print("❌ Google token verification failed:", e)
#             return JsonResponse({'error': 'Invalid token'}, status=400)

#     return JsonResponse({'error': 'POST only'}, status=405)



class ProfileView(APIView):
    permission_classes = [IsAuthenticated]

    def get(self, request):
        profile, _ = Profile.objects.get_or_create(user=request.user)
        serializer = ProfileSerializer(profile, context={'request': request})
        return Response(serializer.data)

    def put(self, request):
        profile, _ = Profile.objects.get_or_create(user=request.user)
        serializer = ProfileSerializer(profile, data=request.data, partial=True, context={'request': request})
        if serializer.is_valid():
            serializer.save()
            return Response(serializer.data)
        return Response(serializer.errors, status=400)
    
class DeleteProfilePictureView(APIView):
    permission_classes = [IsAuthenticated]

    def delete(self, request):  # ✅ FIXED INDENTATION
        profile, _ = Profile.objects.get_or_create(user=request.user)
        if profile.profile_picture:
            profile.profile_picture.delete(save=True)
            return Response({'message': 'Profile picture deleted.'}, status=204)
        return Response({'message': 'No profile picture to delete.'}, status=400)



@csrf_exempt
def google_login(request):
    if request.method == 'POST':
        data = json.loads(request.body)
        token = data.get('id_token')
        print("🌐 Received id_token:", token)

        try:
            idinfo = id_token.verify_oauth2_token(token, requests.Request())
            print("✅ Verified:", idinfo.get("email"))

            email = idinfo['email']
            name = idinfo.get('name', '')
            username = email.split('@')[0]

            user, _ = User.objects.get_or_create(email=email, defaults={
                'username': username,
                'first_name': name,
            })

            # ✅ Generate JWT tokens
            refresh = RefreshToken.for_user(user)
            return JsonResponse({
                'access': str(refresh.access_token),
                'refresh': str(refresh),
                'email': user.email,
            })

        except ValueError as e:
            print("❌ Google token verification failed:", e)
            return JsonResponse({'error': 'Invalid token'}, status=400)

    return JsonResponse({'error': 'POST only'}, status=405)
