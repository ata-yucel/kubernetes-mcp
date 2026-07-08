# Prompt örnekleri

Claude Desktop'ta MCP bağlıyken sorulabilecek şeyler. Kopyala yapıştır. Cluster boşsa önce `demos/`
altındakileri kurun (bkz. ana README).

## Genel bakış

- cluster'daki bütün namespace'leri listele
- kube-system'de neler çalışıyor, kısaca özetle
- şu an kaç pod var, kaçı gerçekten çalışıyor durumda

## Kaynak kullanımı

- hangi pod ne kadar CPU ve RAM kullanıyor, en çok harcayandan başlayarak sırala
- node'un toplam CPU ve RAM kullanımı yüzde kaç
- default namespace'teki pod'ların kaynak kullanımını tablo yapar mısın

## Sorun teşhisi

- Running olmayan pod var mı, varsa neden
- crashloop pod'unun loglarına bak, neden çöküyor
- son çıkan Warning event'leri göster

## Operasyon

- web deployment'ını 5 replikaya çıkar
- web'i tekrar 2 replikaya indir
- cpu-hog deployment'ını yeniden başlat
- crashloop pod'unu sil

## Playground senaryoları (demos/ kuruluysa)

- cpu-hog neden bu kadar CPU yiyor, bu pod ne yapıyor
- memory-hog ne kadar RAM tutuyor, limitine yakın mı
- crashloop neden sürekli restart alıyor, container'ın exit code'u ne
- web uygulamasının kaç replikası var, hepsi sağlıklı mı

## Karışık

- bu cluster'ın genel durumunu bir paragrafla özetle
- bir şeyler ters giderse ilk nereye bakmam lazım, bu cluster'a göre söyle
