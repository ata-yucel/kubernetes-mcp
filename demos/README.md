# Denemelik iş yükleri

Deneme amaçlı birkaç iş yükü oluşturularak , claude ile daha sağlıklı denemeler yapabilmek adına bazı manifest yaml'ları düzenlendi.

Kur:

```bash
kubectl apply -f demos/playground.yaml
```

İçerik:

- **cpu-hog**: sonsuz döngüyle CPU yiyen bir pod. "En çok CPU kullanan pod hangisi" sorusu için.
- **memory-hog**: ~120Mi RAM tutan bir pod. "Kim RAM harcıyor, limitine yakın mı" için.
- **crashloop**: açılır açılmaz hata verip çöken pod, CrashLoopBackOff'a düşer. "Bu pod neden çöküyor,
  loglarına bak" için.
- **web**: 3 replikalı normal bir nginx + service. Ölçekleme ve restart denemeleri için.

Hepsi `default` namespace'e kuruluyor ve `demo: mcp-playground` etiketli. Claude'a sorulabilecek
promptlar ana klasördeki `PROMPTS.md` içinde.

Temizlik:

```bash
kubectl delete -f demos/playground.yaml
# ya da etikete göre:
kubectl delete deploy,svc -l demo=mcp-playground
```
