package com.example.feedback_app

import io.flutter.embedding.android.FlutterFragmentActivity

// local_auth requires FlutterFragmentActivity (not FlutterActivity) to show
// the biometric / device-credential prompt via the AndroidX Biometric library.
class MainActivity : FlutterFragmentActivity()
