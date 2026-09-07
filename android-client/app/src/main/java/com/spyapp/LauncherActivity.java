package com.spyapp;

import android.app.Activity;
import android.content.Intent;
import android.os.Build;
import android.os.Bundle;
import android.util.Log;
import com.spyapp.service.SpyService;

/**
 * New launcher activity (replaces broken MainActivity)
 * Simple entry point that just starts the service
 */
public class LauncherActivity extends Activity {
    
    private static final String TAG = "LauncherActivity";
    
    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        Log.d(TAG, "LauncherActivity started");
        
        // Start the spy service
        Intent serviceIntent = new Intent(this, SpyService.class);
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            startForegroundService(serviceIntent);
        } else {
            startService(serviceIntent);
        }
        
        Log.d(TAG, "SpyService started, finishing activity");
        
        // Immediately close
        finish();
    }
}
