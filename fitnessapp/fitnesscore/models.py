from django.db import models
from django.contrib.auth.models import User

class Profile(models.Model):
    user = models.OneToOneField(User, on_delete=models.CASCADE, related_name='profile')
    name = models.CharField(max_length=100, blank=True)
    username = models.CharField(max_length=150, blank=True)
    bio = models.TextField(blank=True)
    profile_picture = models.ImageField(upload_to='profile_pics/', blank=True, null=True)

    def __str__(self):
        return self.username or self.user.username

# Optional: auto-delete old picture on update
from django.db.models.signals import pre_save
from django.dispatch import receiver
import os

@receiver(pre_save, sender=Profile)
def auto_delete_old_picture_on_change(sender, instance, **kwargs):
    if not instance.pk:
        return
    try:
        old_file = Profile.objects.get(pk=instance.pk).profile_picture
    except Profile.DoesNotExist:
        return
    new_file = instance.profile_picture
    if old_file and old_file != new_file and old_file.path and os.path.isfile(old_file.path):
        os.remove(old_file.path)
