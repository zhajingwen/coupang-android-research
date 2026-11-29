package com.probe.att;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.security.keystore.KeyGenParameterSpec;
import android.security.keystore.KeyProperties;
import android.util.Log;

import java.io.File;
import java.io.FileOutputStream;
import java.nio.charset.StandardCharsets;
import java.security.KeyPairGenerator;
import java.security.KeyStore;
import java.security.cert.Certificate;
import java.security.cert.X509Certificate;

/**
 * TEE hardware key-attestation probe.
 *
 * Generates (or refreshes) an EC key inside AndroidKeyStore with
 * setAttestationChallenge(), then parses the leaf certificate's
 * Android KeyDescription extension (OID 1.3.6.1.4.1.11129.2.1.17)
 * and every attested extension on the chain.
 *
 * Output goes to logcat (tag ATTPROBE) and to the app's private
 * files/att.txt, readable via `adb shell run-as com.probe.att cat files/att.txt`.
 *
 * Invoke:  adb shell am broadcast -a com.probe.att.RUN -n com.probe.att/.R \
 *              --es challenge "<nonce>"
 */
public class R extends BroadcastReceiver {

    static final String TAG = "ATTPROBE";
    static final String ALIAS = "coupang_att_probe";
    static final String KM_ATTEST_OID = "1.3.6.1.4.1.11129.2.1.17";
    static final String KM_ATTEST_OID_OLD = "1.3.6.1.4.1.11129.2.1.17";

    static final StringBuilder OUT = new StringBuilder();

    static synchronized void p(String s) {
        Log.i(TAG, s);
        OUT.append(s).append('\n');
    }

    @Override
    public void onReceive(Context ctx, Intent intent) {
        final String challenge = intent.getStringExtra("challenge") != null
                ? intent.getStringExtra("challenge")
                : "coupang-probe-" + System.currentTimeMillis();
        final Context app = ctx.getApplicationContext();
        new Thread(new Runnable() {
            @Override
            public void run() {
                try {
                    R.run(app, challenge);
                } catch (Throwable t) {
                    p("FATAL " + t);
                } finally {
                    try {
                        File f = new File(app.getFilesDir(), "att.txt");
                        FileOutputStream fos = new FileOutputStream(f, false);
                        fos.write(OUT.toString().getBytes(StandardCharsets.UTF_8));
                        fos.close();
                    } catch (Throwable ignored) {
                    }
                }
            }
        }).start();
    }

    static void run(Context ctx, String challenge) throws Exception {
        p("=== ATTPROBE start " + new java.util.Date() + " ===");
        p("android=" + android.os.Build.VERSION.RELEASE
                + " sdk=" + android.os.Build.VERSION.SDK_INT
                + " model=" + android.os.Build.MODEL
                + " fingerprint=" + android.os.Build.FINGERPRINT);
        p("challenge=" + challenge);

        KeyStore ks = KeyStore.getInstance("AndroidKeyStore");
        ks.load(null);
        if (ks.containsAlias(ALIAS)) {
            ks.deleteEntry(ALIAS);
            p("deleted previous key");
        }
        KeyPairGenerator kpg = KeyPairGenerator.getInstance(
                KeyProperties.KEY_ALGORITHM_EC, "AndroidKeyStore");
        kpg.initialize(new KeyGenParameterSpec.Builder(ALIAS, KeyProperties.PURPOSE_SIGN)
                .setDigests(KeyProperties.DIGEST_SHA256)
                .setAttestationChallenge(challenge.getBytes(StandardCharsets.UTF_8))
                .build());
        kpg.generateKeyPair();
        p("key generated: " + ALIAS);

        Certificate[] chain = ks.getCertificateChain(ALIAS);
        p("chain length=" + chain.length);
        for (int i = 0; i < chain.length; i++) {
            X509Certificate c = (X509Certificate) chain[i];
            p("--- cert[" + i + "] subject=" + c.getSubjectX500Principal().getName()
                    + " issuer=" + c.getIssuerX500Principal().getName());
            byte[] ext = c.getExtensionValue(KM_ATTEST_OID);
            if (ext != null) {
                p("    KeyDescription extension present, " + ext.length + " bytes");
                // getExtensionValue returns OCTET STRING wrapping the SEQUENCE
                byte[] seq = Der.unwrapOctetString(ext);
                Der.dump(seq, "    ", 0);
                Der.analyseKeyDescription(seq);
            }
        }
        p("=== ATTPROBE end ===");
    }
}
