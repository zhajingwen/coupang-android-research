package com.coupang.mobile.signature;

import com.coupang.mobile.device.security.sdk.DeviceSecuritySdk;
import com.coupang.mobile.signature.log.SecuritySdkLogUpload;
import com.tencent.imsdk.BaseConstants;
import java.util.LinkedHashMap;
import java.util.Map;

/* JADX INFO: loaded from: classes2.dex */
public class SignatureGeneratorImpl implements SignatureGenerator {
    /* JADX WARN: Code duplicated, block: B:27:0x0075  */
    @Override // com.coupang.mobile.signature.SignatureGenerator
    public SignResult signData(String str, String str2, String str3, boolean z9, String str4) {
        String str5;
        String str6;
        int i9;
        String str7;
        if (str == null) {
            return new SignResult("", 10001, "headers is null");
        }
        if (str2 == null) {
            return new SignResult("", 10002, "appVersion is null");
        }
        if (str3 == null) {
            return new SignResult("", BaseConstants.ERR_SVR_GROUP_API_NAME_ERROR, "packageName is null");
        }
        if (!z9) {
            return new SignResult("", BaseConstants.ERR_SVR_GROUP_INVALID_PARAMETERS, "sign is not open");
        }
        if (str4 == null) {
            return new SignResult("", BaseConstants.ERR_SVR_GROUP_ACOUNT_COUNT_LIMIT, "version is null");
        }
        int i10 = 0;
        if (SignatureSkipConfig.INSTANCE.b(str)) {
            SignatureNativeLoader.INSTANCE.g();
            return new SignResult("", 0, "skipped by whitelist");
        }
        long jCurrentTimeMillis = System.currentTimeMillis();
        String strB = GlobalConfig.b();
        if (strB != null) {
            String[] strArrSplit = strB.split("\\|");
            if (strArrSplit.length == 2) {
                str6 = strArrSplit[0];
                str5 = strArrSplit[1];
            } else {
                str5 = "";
                str6 = str5;
            }
        } else {
            str5 = "";
            str6 = str5;
        }
        String string = Long.toString(jCurrentTimeMillis, 32);
        LinkedHashMap linkedHashMap = new LinkedHashMap();
        linkedHashMap.put("c1", "1");
        linkedHashMap.put("c2", "1.0.1");
        linkedHashMap.put("c3", String.valueOf(jCurrentTimeMillis));
        linkedHashMap.put("c4", str5);
        linkedHashMap.put("c5", str3);
        linkedHashMap.put("c6", str2);
        linkedHashMap.put("c7", str6);
        linkedHashMap.put("c8", string);
        StringBuilder sb = new StringBuilder();
        boolean z10 = true;
        for (Map.Entry entry : linkedHashMap.entrySet()) {
            if (!z10) {
                sb.append("&");
            }
            String str8 = (String) entry.getKey();
            String str9 = (String) entry.getValue();
            sb.append(str8);
            sb.append("=");
            sb.append(str9);
            z10 = false;
        }
        String string2 = sb.toString();
        String strS = DeviceSecuritySdk.s(str, string2, jCurrentTimeMillis, z9, str4);
        SignatureNativeLoader.INSTANCE.d();
        SecuritySdkLogUpload.uploadLogForSign(str, string2, jCurrentTimeMillis, z9, str4, strS);
        String[] strArrSplit2 = strS.split("\\|");
        if (strArrSplit2.length == 2) {
            try {
                i9 = Integer.parseInt(strArrSplit2[0]);
            } catch (NumberFormatException unused) {
                i9 = -1;
            }
            i10 = i9;
            str7 = strArrSplit2[1];
        } else {
            str7 = "";
        }
        return new SignResult(str7, i10, "");
    }
}
