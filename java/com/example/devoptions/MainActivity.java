package com.example.devoptions;

import android.app.Activity;
import android.content.Intent;
import android.os.Bundle;
import android.provider.Settings;

public class MainActivity extends Activity {
    @Override
    protected void onCreate(Bundle state) {
        super.onCreate(state);
        if (developerOptionsEnabled()) {
            openWirelessDebuggingOverDeveloperOptions();
        } else {
            openDeveloperOptions();
        }
        finish();
    }

    private boolean developerOptionsEnabled() {
        return Settings.Global.getInt(getContentResolver(),
                Settings.Global.DEVELOPMENT_SETTINGS_ENABLED, 0) != 0;
    }

    private void openWirelessDebuggingOverDeveloperOptions() {
        if (tryOpenOverDeveloperOptions(
                new Intent("android.settings.WIRELESS_DEBUGGING_SETTINGS"))) {
            return;
        }
        try {
            Intent vivo = new Intent(Intent.ACTION_MAIN);
            vivo.setClassName("com.android.settings",
                    "com.vivo.settings.VivoSubSettings");
            vivo.putExtra(":settings:show_fragment",
                    "com.android.settings.development.WirelessDebuggingFragment");
            if (tryOpenOverDeveloperOptions(vivo)) {
                return;
            }
        } catch (Exception ignored) {
        }
        openDeveloperOptions();
    }

    private boolean tryOpenOverDeveloperOptions(Intent top) {
        try {
            if (getPackageManager().resolveActivity(top, 0) == null) {
                return false;
            }
            startActivities(new Intent[]{
                    new Intent(Settings.ACTION_APPLICATION_DEVELOPMENT_SETTINGS),
                    top
            });
            return true;
        } catch (Exception ignored) {
            return false;
        }
    }

    private void openDeveloperOptions() {
        if (tryOpen(new Intent(Settings.ACTION_APPLICATION_DEVELOPMENT_SETTINGS))) {
            return;
        }
        tryOpen(new Intent(Settings.ACTION_DEVICE_INFO_SETTINGS));
    }

    private boolean tryOpen(Intent intent) {
        try {
            startActivity(intent);
            return true;
        } catch (Exception ignored) {
            return false;
        }
    }
}
