#!/system/bin/sh
OUT=/sdcard/px/result.txt; : > $OUT
R=$(curl -s -m 7 -x socks5h://218.52.200.62:1080 "http://ip-api.com/json?fields=country,query" 2>/dev/null | tr -d "\n")
echo "218.52.200.62:1080|socks5h|SK Broadband Co Ltd|$R" >> $OUT
R=$(curl -s -m 7 -x socks4a://158.247.216.192:7777 "http://ip-api.com/json?fields=country,query" 2>/dev/null | tr -d "\n")
echo "158.247.216.192:7777|socks4a|The Constant Company, |$R" >> $OUT
R=$(curl -s -m 7 -x http://119.28.155.151:3128 "http://ip-api.com/json?fields=country,query" 2>/dev/null | tr -d "\n")
echo "119.28.155.151:3128|http|ComsenzNet|$R" >> $OUT
R=$(curl -s -m 7 -x socks5h://43.155.128.61:1080 "http://ip-api.com/json?fields=country,query" 2>/dev/null | tr -d "\n")
echo "43.155.128.61:1080|socks5h|Shenzhen Tencent Compu|$R" >> $OUT
R=$(curl -s -m 7 -x http://125.135.163.211:3120 "http://ip-api.com/json?fields=country,query" 2>/dev/null | tr -d "\n")
echo "125.135.163.211:3120|http|KORNET|$R" >> $OUT
R=$(curl -s -m 7 -x socks5h://125.130.120.93:1080 "http://ip-api.com/json?fields=country,query" 2>/dev/null | tr -d "\n")
echo "125.130.120.93:1080|socks5h|Korea Telecom|$R" >> $OUT
R=$(curl -s -m 7 -x http://219.249.37.107:8380 "http://ip-api.com/json?fields=country,query" 2>/dev/null | tr -d "\n")
echo "219.249.37.107:8380|http|SK Broadband Co Ltd|$R" >> $OUT
R=$(curl -s -m 7 -x socks5h://222.102.194.158:1111 "http://ip-api.com/json?fields=country,query" 2>/dev/null | tr -d "\n")
echo "222.102.194.158:1111|socks5h|Korea Telecom|$R" >> $OUT
R=$(curl -s -m 7 -x socks5h://134.185.108.49:20002 "http://ip-api.com/json?fields=country,query" 2>/dev/null | tr -d "\n")
echo "134.185.108.49:20002|socks5h|Oracle Corporation|$R" >> $OUT
R=$(curl -s -m 7 -x http://175.215.147.9:3120 "http://ip-api.com/json?fields=country,query" 2>/dev/null | tr -d "\n")
echo "175.215.147.9:3120|http|Korea Telecom|$R" >> $OUT
R=$(curl -s -m 7 -x http://121.146.168.97:3080 "http://ip-api.com/json?fields=country,query" 2>/dev/null | tr -d "\n")
echo "121.146.168.97:3080|http|Korea Telecom|$R" >> $OUT
R=$(curl -s -m 7 -x socks5h://182.231.145.236:1080 "http://ip-api.com/json?fields=country,query" 2>/dev/null | tr -d "\n")
echo "182.231.145.236:1080|socks5h|LG POWERCOMM|$R" >> $OUT
R=$(curl -s -m 7 -x http://43.155.203.19:3128 "http://ip-api.com/json?fields=country,query" 2>/dev/null | tr -d "\n")
echo "43.155.203.19:3128|http|Shenzhen Tencent Compu|$R" >> $OUT
R=$(curl -s -m 7 -x http://221.161.204.152:3016 "http://ip-api.com/json?fields=country,query" 2>/dev/null | tr -d "\n")
echo "221.161.204.152:3016|http|Korea Telecom|$R" >> $OUT
R=$(curl -s -m 7 -x socks5h://58.229.240.204:9050 "http://ip-api.com/json?fields=country,query" 2>/dev/null | tr -d "\n")
echo "58.229.240.204:9050|socks5h|SK Broadband Co Ltd|$R" >> $OUT
R=$(curl -s -m 7 -x http://119.28.233.241:3128 "http://ip-api.com/json?fields=country,query" 2>/dev/null | tr -d "\n")
echo "119.28.233.241:3128|http|ComsenzNet|$R" >> $OUT
R=$(curl -s -m 7 -x http://175.215.145.203:3072 "http://ip-api.com/json?fields=country,query" 2>/dev/null | tr -d "\n")
echo "175.215.145.203:3072|http|Korea Telecom|$R" >> $OUT
R=$(curl -s -m 7 -x http://183.104.30.49:3152 "http://ip-api.com/json?fields=country,query" 2>/dev/null | tr -d "\n")
echo "183.104.30.49:3152|http|Korea Telecom|$R" >> $OUT
R=$(curl -s -m 7 -x socks4a://43.155.130.224:443 "http://ip-api.com/json?fields=country,query" 2>/dev/null | tr -d "\n")
echo "43.155.130.224:443|socks4a|Shenzhen Tencent Compu|$R" >> $OUT
R=$(curl -s -m 7 -x http://175.215.192.100:3020 "http://ip-api.com/json?fields=country,query" 2>/dev/null | tr -d "\n")
echo "175.215.192.100:3020|http|Korea Telecom|$R" >> $OUT
R=$(curl -s -m 7 -x socks5h://43.108.46.4:9050 "http://ip-api.com/json?fields=country,query" 2>/dev/null | tr -d "\n")
echo "43.108.46.4:9050|socks5h|Alibaba (US) Technolog|$R" >> $OUT
R=$(curl -s -m 7 -x http://175.215.147.63:3084 "http://ip-api.com/json?fields=country,query" 2>/dev/null | tr -d "\n")
echo "175.215.147.63:3084|http|Korea Telecom|$R" >> $OUT
R=$(curl -s -m 7 -x socks5h://43.128.140.213:1080 "http://ip-api.com/json?fields=country,query" 2>/dev/null | tr -d "\n")
echo "43.128.140.213:1080|socks5h|Shenzhen Tencent Compu|$R" >> $OUT
R=$(curl -s -m 7 -x socks5h://152.67.221.233:8008 "http://ip-api.com/json?fields=country,query" 2>/dev/null | tr -d "\n")
echo "152.67.221.233:8008|socks5h|Oracle Corporation|$R" >> $OUT
R=$(curl -s -m 7 -x socks5h://43.155.143.227:1080 "http://ip-api.com/json?fields=country,query" 2>/dev/null | tr -d "\n")
echo "43.155.143.227:1080|socks5h|Shenzhen Tencent Compu|$R" >> $OUT
R=$(curl -s -m 7 -x http://39.112.232.72:8080 "http://ip-api.com/json?fields=country,query" 2>/dev/null | tr -d "\n")
echo "39.112.232.72:8080|http|SK Broadband Co Ltd|$R" >> $OUT
R=$(curl -s -m 7 -x http://211.197.173.196:3064 "http://ip-api.com/json?fields=country,query" 2>/dev/null | tr -d "\n")
echo "211.197.173.196:3064|http|Korea Telecom|$R" >> $OUT
R=$(curl -s -m 7 -x http://221.156.27.160:3156 "http://ip-api.com/json?fields=country,query" 2>/dev/null | tr -d "\n")
echo "221.156.27.160:3156|http|Korea Telecom|$R" >> $OUT
R=$(curl -s -m 7 -x http://221.141.140.132:8118 "http://ip-api.com/json?fields=country,query" 2>/dev/null | tr -d "\n")
echo "221.141.140.132:8118|http|SK Broadband Co Ltd|$R" >> $OUT
R=$(curl -s -m 7 -x http://175.215.192.34:3184 "http://ip-api.com/json?fields=country,query" 2>/dev/null | tr -d "\n")
echo "175.215.192.34:3184|http|Korea Telecom|$R" >> $OUT
R=$(curl -s -m 7 -x socks5h://146.56.158.84:22222 "http://ip-api.com/json?fields=country,query" 2>/dev/null | tr -d "\n")
echo "146.56.158.84:22222|socks5h|Oracle Corporation|$R" >> $OUT
R=$(curl -s -m 7 -x http://14.34.180.21:38157 "http://ip-api.com/json?fields=country,query" 2>/dev/null | tr -d "\n")
echo "14.34.180.21:38157|http|Korea Telecom|$R" >> $OUT
R=$(curl -s -m 7 -x socks5h://8.213.128.6:5566 "http://ip-api.com/json?fields=country,query" 2>/dev/null | tr -d "\n")
echo "8.213.128.6:5566|socks5h|Alibaba (US) Technolog|$R" >> $OUT
R=$(curl -s -m 7 -x socks5h://119.28.234.212:1080 "http://ip-api.com/json?fields=country,query" 2>/dev/null | tr -d "\n")
echo "119.28.234.212:1080|socks5h|ComsenzNet|$R" >> $OUT
R=$(curl -s -m 7 -x socks4a://58.235.170.51:5678 "http://ip-api.com/json?fields=country,query" 2>/dev/null | tr -d "\n")
echo "58.235.170.51:5678|socks4a|SK Broadband Co Ltd|$R" >> $OUT
R=$(curl -s -m 7 -x http://43.155.222.216:3128 "http://ip-api.com/json?fields=country,query" 2>/dev/null | tr -d "\n")
echo "43.155.222.216:3128|http|Shenzhen Tencent Compu|$R" >> $OUT
R=$(curl -s -m 7 -x http://125.135.190.164:3176 "http://ip-api.com/json?fields=country,query" 2>/dev/null | tr -d "\n")
echo "125.135.190.164:3176|http|Korea Telecom|$R" >> $OUT
R=$(curl -s -m 7 -x http://61.111.251.68:80 "http://ip-api.com/json?fields=country,query" 2>/dev/null | tr -d "\n")
echo "61.111.251.68:80|http|Sejong Networks|$R" >> $OUT
echo DONE >> $OUT
