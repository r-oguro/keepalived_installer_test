# 不足しているパッケージと、それらが依存しているパッケージのリストを作成
LANG=C apt-cache depends --recurse --no-suggests --no-conflicts --no-breaks --no-replaces --no-enhances \
  liblua5.3-0 libfsverity0 rpcbind keyutils rpm2cpio debugedit | \
  grep -E '^([[:space:]]|\t)*(Depends|PreDepends|Recommends):' | \
  awk '{print $2}' | sed 's/<//;s/>//' | sort -u > fix_list.txt
printf "liblua5.3-0\nlibfsverity0\nrpcbind\nkeyutils\nrpm2cpio\ndebugedit\n" >> download_list.txt
# パッケージのダウンロード
cat download_list.txt | xargs -r -n 1 apt download 2>/dev/null
# 新しい Packages.gz 目次ファイルを作成
dpkg-scanpackages . /dev/null | gzip -9c > Packages.gz

# 対象のホストで実行する
echo "deb [trusted=yes] file:///tmp/fix_broken_deb ./" > /etc/apt/sources.list.d/local_offline2.list
apt update
apt apt --fix-broken install -y

# 後始末
rm -rf /tmp/fix_broken_deb /etc/apt/sources.list.d/local_offline2.list
