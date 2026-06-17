# --- google_sign_in plugin (v7.2.x) references Identity API classes ---
# These classes are not present because play-services-auth is pinned to 20.7.0
# (required by smart_auth for the legacy Credentials API).
# The -dontwarn rules tell R8 to ignore the missing references at compile time.
-dontwarn com.google.android.gms.auth.api.identity.ClearTokenRequest$Builder
-dontwarn com.google.android.gms.auth.api.identity.ClearTokenRequest
-dontwarn com.google.android.gms.auth.api.identity.RevokeAccessRequest$Builder
-dontwarn com.google.android.gms.auth.api.identity.RevokeAccessRequest
