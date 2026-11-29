package com.probe.att;

/**
 * Minimal DER walker — enough to read the Android KeyDescription
 * (OID 1.3.6.1.4.1.11129.2.1.17) and its RootOfTrust ([704]).
 *
 * KeyDescription ::= SEQUENCE {
 *   attestationVersion       INTEGER,
 *   attestationSecurityLevel SecurityLevel,      -- 0 Software, 1 TEE, 2 StrongBox
 *   keymasterVersion         INTEGER,
 *   keymasterSecurityLevel   SecurityLevel,
 *   attestationChallenge     OCTET STRING,
 *   uniqueId                 OCTET STRING,
 *   softwareEnforced         AuthorizationList,
 *   teeEnforced              AuthorizationList }
 *
 * TAG_ROOT_OF_TRUST = 704  -> context-specific constructed tag, DER bytes BF 85 40
 *   RootOfTrust ::= SEQUENCE {
 *     verifiedBootKey   OCTET STRING,
 *     deviceLocked      BOOLEAN,
 *     verifiedBootState ENUMERATED,   -- 0 Verified(green) 1 SelfSigned 2 Unverified 3 Failed
 *     verifiedBootHash  OCTET STRING OPTIONAL }
 */
public final class Der {

    private Der() {
    }

    static final String[] SEC_LEVEL = {"Software", "TrustedEnvironment(TEE)", "StrongBox"};
    static final String[] BOOT_STATE = {"Verified(green)", "SelfSigned(yellow)",
            "Unverified(orange)", "Failed(red)"};

    // ---------------------------------------------------------------- parsing

    static byte[] unwrapOctetString(byte[] der) {
        // getExtensionValue() wraps the extension value in an OCTET STRING
        int[] off = {0};
        int tag = der[off[0]++] & 0xFF;
        int len = readLen(der, off);
        if (tag != 0x04 || len <= 0 || off[0] + len > der.length) {
            return der;
        }
        byte[] out = new byte[len];
        System.arraycopy(der, off[0], out, 0, len);
        return out;
    }

    private static int readLen(byte[] b, int[] off) {
        int first = b[off[0]++] & 0xFF;
        if (first < 0x80) {
            return first;
        }
        int n = first & 0x7F;
        int v = 0;
        for (int i = 0; i < n; i++) {
            v = (v << 8) | (b[off[0]++] & 0xFF);
        }
        return v;
    }

    /** Reads one TLV header; returns {tagClass, constructed, tagNum, headerLen, contentLen}. */
    private static int[] header(byte[] b, int off) {
        int first = b[off] & 0xFF;
        int cls = first & 0xC0;
        boolean cons = (first & 0x20) != 0;
        int num = first & 0x1F;
        int p = off + 1;
        if (num == 0x1F) {
            num = 0;
            int c;
            do {
                c = b[p++] & 0xFF;
                num = (num << 7) | (c & 0x7F);
            } while ((c & 0x80) != 0);
        }
        int[] o = {p};
        int len = readLen(b, o);
        return new int[]{cls, cons ? 1 : 0, num, o[0] - off, len};
    }

    /** Generic dump, depth-limited. */
    static void dump(byte[] b, String indent, int depth) {
        if (depth > 6) {
            return;
        }
        int off = 0;
        while (off < b.length - 1) {
            int[] h = header(b, off);
            int contentOff = off + h[3];
            int len = h[4];
            if (contentOff + len > b.length || len < 0) {
                R.p(indent + "<bad TLV at " + off + ">");
                return;
            }
            String tagName = h[0] == 0xC0 ? ("ctx[" + h[2] + "]") :
                    h[0] == 0x80 ? ("ctxprim[" + h[2] + "]") : ("tag0x" + Integer.toHexString(h[2]));
            String hex = toHex(b, contentOff, Math.min(len, 48));
            if (h[1] == 1 && len > 0 && h[0] == 0xC0) {
                R.p(indent + tagName + " (constructed, " + len + "B)");
                byte[] inner = new byte[len];
                System.arraycopy(b, contentOff, inner, 0, len);
                dump(inner, indent + "  ", depth + 1);
            } else {
                R.p(indent + tagName + " len=" + len + " " + hex + (len > 48 ? "..." : ""));
            }
            off = contentOff + len;
        }
    }

    /** Extract the fields we actually care about. */
    static void analyseKeyDescription(byte[] seq) {
        try {
            int[] h = header(seq, 0);
            int off = h[3];
            int end = off + h[4];
            // 8 SEQUENCE members, in order
            int[] version = null, secLevel = null, kmVersion = null, kmLevel = null;
            byte[] challenge = null;
            int[] teeOff = null;
            int idx = 0;
            while (off < end) {
                int[] ch = header(seq, off);
                int cOff = off + ch[3];
                int cLen = ch[4];
                switch (idx) {
                    case 0: version = intOf(seq, cOff, cLen); break;
                    case 1: secLevel = intOf(seq, cOff, cLen); break;
                    case 2: kmVersion = intOf(seq, cOff, cLen); break;
                    case 3: kmLevel = intOf(seq, cOff, cLen); break;
                    case 4: challenge = slice(seq, cOff, cLen); break;
                    case 6: /* softwareEnforced */ break;
                    case 7: teeOff = new int[]{cOff, cLen}; break;
                    default: break;
                }
                off = cOff + cLen;
                idx++;
            }
            R.p("  [KeyDescription]");
            R.p("    attestationVersion = " + (version == null ? "?" : "" + version[0]));
            R.p("    attestationSecurityLevel = " + lvl(secLevel));
            R.p("    keymasterVersion = " + (kmVersion == null ? "?" : "" + kmVersion[0]));
            R.p("    keymasterSecurityLevel = " + lvl(kmLevel));
            R.p("    attestationChallenge = \""
                    + (challenge == null ? "?" : new String(challenge)) + "\"");

            if (teeOff != null) {
                findRootOfTrust(seq, teeOff[0], teeOff[1]);
            }
        } catch (Throwable t) {
            R.p("  analyse failed: " + t);
        }
    }

    private static String lvl(int[] v) {
        if (v == null) return "?";
        int i = v[0];
        return i + " (" + (i >= 0 && i < SEC_LEVEL.length ? SEC_LEVEL[i] : "?") + ")";
    }

    /** Scans an AuthorizationList for TAG_ROOT_OF_TRUST (704). */
    private static void findRootOfTrust(byte[] b, int off, int len) {
        int end = off + len;
        while (off < end) {
            int[] h = header(b, off);
            int cOff = off + h[3];
            int cLen = h[4];
            if (h[2] == 704) {
                R.p("    RootOfTrust found at offset " + off + ", content " + cLen + "B");
                int inner = cOff;
                // [704] is EXPLICIT: content is a SEQUENCE
                int[] sh = header(b, inner);
                int sOff = inner + sh[3];
                int sEnd = sOff + sh[4];
                int field = 0;
                while (sOff < sEnd) {
                    int[] fh = header(b, sOff);
                    int fOff = sOff + fh[3];
                    int fLen = fh[4];
                    if (field == 0) {
                        R.p("      verifiedBootKey   = " + toHex(b, fOff, fLen));
                    } else if (field == 1) {
                        R.p("      deviceLocked      = " + (fLen > 0 && b[fOff] != 0)
                                + "  (raw " + toHex(b, fOff, fLen) + ")");
                    } else if (field == 2) {
                        int v = fLen > 0 ? (b[fOff] & 0xFF) : -1;
                        R.p("      verifiedBootState = " + v + " ("
                                + (v >= 0 && v < BOOT_STATE.length ? BOOT_STATE[v] : "?") + ")");
                    } else if (field == 3) {
                        R.p("      verifiedBootHash  = " + toHex(b, fOff, fLen));
                    }
                    field++;
                    sOff = fOff + fLen;
                }
                return;
            }
            off = cOff + cLen;
        }
        R.p("    RootOfTrust NOT found in teeEnforced");
    }

    // ---------------------------------------------------------------- helpers

    private static int[] intOf(byte[] b, int off, int len) {
        int v = 0;
        for (int i = 0; i < len; i++) {
            v = (v << 8) | (b[off + i] & 0xFF);
        }
        return new int[]{v};
    }

    private static byte[] slice(byte[] b, int off, int len) {
        byte[] o = new byte[len];
        System.arraycopy(b, off, o, 0, len);
        return o;
    }

    static String toHex(byte[] b, int off, int len) {
        StringBuilder sb = new StringBuilder(len * 2);
        for (int i = 0; i < len; i++) {
            sb.append(String.format("%02X", b[off + i]));
        }
        return sb.toString();
    }
}
