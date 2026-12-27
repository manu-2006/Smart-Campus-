package in.smartcampus.app;

import android.Manifest;
import android.app.Activity;
import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.net.Uri;
import android.os.Build;
import android.os.Bundle;
import android.webkit.JavascriptInterface;
import android.webkit.ValueCallback;
import android.webkit.WebChromeClient;
import android.webkit.WebResourceRequest;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import org.json.JSONObject;

public class MainActivity extends Activity {
    private WebView web;
    private ValueCallback<Uri[]> chooser;
    private String pending;          // a tapped notification waiting to be shown
    private boolean loaded;
    private static final int PICK = 7, NOTIF = 8;
    private static final String CHANNEL = "campus";
    private int nid = 1;

    @Override protected void onCreate(Bundle b) {
        super.onCreate(b);
        NotificationManager nm = getSystemService(NotificationManager.class);
        nm.createNotificationChannel(new NotificationChannel(CHANNEL, "Campus alerts", NotificationManager.IMPORTANCE_DEFAULT));
        web = new WebView(this);
        setContentView(web);
        WebSettings s = web.getSettings();
        s.setJavaScriptEnabled(true);
        s.setDomStorageEnabled(true);            // keeps the signed-in session, theme and notification settings
        s.setAllowFileAccess(false);
        s.setAllowContentAccess(false);
        s.setMediaPlaybackRequiresUserGesture(true);
        s.setMixedContentMode(WebSettings.MIXED_CONTENT_NEVER_ALLOW);
        web.addJavascriptInterface(new Bridge(), "Android");
        web.setWebViewClient(new WebViewClient() {
            @Override public boolean shouldOverrideUrlLoading(WebView v, WebResourceRequest r) {
                return !r.getUrl().toString().startsWith("file:///android_asset/");   // never leave the app
            }
            @Override public void onPageFinished(WebView v, String url) { loaded = true; deliver(); }
        });
        web.setWebChromeClient(new WebChromeClient() {
            @Override public boolean onShowFileChooser(WebView v, ValueCallback<Uri[]> cb, FileChooserParams p) {
                if (chooser != null) chooser.onReceiveValue(null);
                chooser = cb;
                try { startActivityForResult(p.createIntent(), PICK); }
                catch (Exception e) { chooser = null; return false; }
                return true;
            }
        });
        handle(getIntent());
        // Replace this with your hosted URL once the backend is live.
        web.loadUrl("file:///android_asset/index.html");
    }

    /** A tap on a notification arrives here with the title, body and target. */
    @Override protected void onNewIntent(Intent i) {
        super.onNewIntent(i);
        setIntent(i);
        handle(i);
        deliver();
    }

    private void handle(Intent i) {
        if (i != null && i.hasExtra("nt")) {
            try {
                pending = new JSONObject().put("t", i.getStringExtra("nt")).put("d", i.getStringExtra("nd")).put("k", i.getStringExtra("nk")).toString();
            } catch (Exception e) { pending = null; }
            i.removeExtra("nt");
        }
    }

    private void deliver() {
        if (pending != null && loaded) {
            web.evaluateJavascript("window.__notif&&window.__notif(" + JSONObject.quote(pending) + ")", null);
            pending = null;
        }
    }

    /** Functions the web app can call as window.Android.* */
    private class Bridge {
        @JavascriptInterface public void askNotifPermission() {
            runOnUiThread(() -> {
                if (Build.VERSION.SDK_INT >= 33 && checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED) {
                    requestPermissions(new String[]{Manifest.permission.POST_NOTIFICATIONS}, NOTIF);
                } else reply(true);
            });
        }
        @JavascriptInterface public void notify(String title, String body, String key) {
            if (Build.VERSION.SDK_INT >= 33 && checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED) return;
            int id = nid++;
            Intent it = new Intent(MainActivity.this, MainActivity.class)
                    .putExtra("nt", title).putExtra("nd", body).putExtra("nk", key)
                    .setFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP | Intent.FLAG_ACTIVITY_CLEAR_TOP);
            PendingIntent open = PendingIntent.getActivity(MainActivity.this, id, it, PendingIntent.FLAG_IMMUTABLE | PendingIntent.FLAG_UPDATE_CURRENT);
            Notification n = new Notification.Builder(MainActivity.this, CHANNEL)
                    .setSmallIcon(R.drawable.ic_cap).setContentTitle(title).setContentText(body)
                    .setAutoCancel(true).setContentIntent(open).build();
            getSystemService(NotificationManager.class).notify(id, n);
        }
    }

    private void reply(boolean ok) {
        web.evaluateJavascript("window.__pcb&&window.__pcb(" + ok + ")", null);
    }

    @Override public void onRequestPermissionsResult(int code, String[] perms, int[] res) {
        if (code == NOTIF) reply(res.length > 0 && res[0] == PackageManager.PERMISSION_GRANTED);
    }

    @Override protected void onActivityResult(int req, int res, Intent data) {
        if (req == PICK && chooser != null) {
            chooser.onReceiveValue(WebChromeClient.FileChooserParams.parseResult(res, data));
            chooser = null;
        } else super.onActivityResult(req, res, data);
    }

    @Override public void onBackPressed() {
        web.evaluateJavascript("window.__back&&window.__back()", v -> {
            if (!"true".equals(v)) finish();
        });
    }
}
