# Claude Desktop + minikube

Yerel minikube cluster'ının Claude Desktop üzerinden, doğal dille yönetilebilmesi için hazırlanmış bir
MCP kurulumudur. Pod'ların görüntülenmesi, log okunması, CPU/RAM kullanımının izlenmesi, deployment
ölçeklenmesi gibi işlemler kubectl yazılmadan, Claude'a sorularak gerçekleştirilebilir.

Bağlantı [containers/kubernetes-mcp-server](https://github.com/containers/kubernetes-mcp-server)
tarafından sağlanır; Go ile yazılmış bir MCP server'dır. Kurulum macOS + Apple Silicon üzerinde
gerçekleştirilmiştir.

## Nasıl çalışır

Zincir kısaca şöyledir: Claude Desktop açılışta, npx aracılığıyla bir MCP server başlatır. Bu server,
kubeconfig kullanılarak minikube API'sine bağlanır. Claude'a bir soru yöneltildiğinde ("hangi pod ne
kadar RAM kullanıyor" gibi) uygun araç çağrılır ve cevap cluster'dan getirilir.

```
Claude Desktop  ->  kubernetes-mcp-server  ->  minikube API (127.0.0.1:xxxxx)
   (sohbet)          (Mac üzerinde süreç)        (Docker içindeki cluster)
```

Şu nokta baştan belirtilmelidir: MCP server, kullanıcının makinesinde çalışan normal bir programdır;
cluster'ın içinde değildir. Docker içindeki minikube'a dışarıdan, ağ üzerinden bağlanır.

## Gerekenler

- macOS (Apple Silicon üzerinde denenmiştir)
- minikube (docker driver ile denenmiştir)
- kubectl
- Node.js (npx için)
- Claude Desktop

## Kurulum

**1) Cluster ve metrikler**

```bash
minikube start
minikube addons enable metrics-server
```

metrics-server olmadan CPU/RAM verisi gelmediğinden bu adım zorunludur. Birkaç dakika sonra
`kubectl top nodes` veri vermeye başlar.

**2) Config**

`setup.sh` çalıştırıldığında, sisteme özel config bloğu üretilir:

```bash
./setup.sh
```

Elle yapılmak istenirse, `claude_desktop_config.example.json` içindeki `mcpServers` kısmı Claude
Desktop config dosyasına eklenir. macOS'ta dosya şu konumdadır:

```
~/Library/Application Support/Claude/claude_desktop_config.json
```

Dosyada başka ayarlar bulunuyorsa silinmemeli, yalnızca `mcpServers` bloğu eklenmelidir:

```json
{
  "mcpServers": {
    "kubernetes": {
      "command": "/usr/local/bin/npx",
      "args": ["-y", "kubernetes-mcp-server@latest", "--kubeconfig", "/Users/KULLANICI/.kube/config"],
      "env": { "PATH": "/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin" }
    }
  }
}
```

`command` ve `PATH` alanlarının neden tam yol içerdiği, aşağıdaki "Dikkat edilmesi gereken noktalar"
bölümünde açıklanmıştır.

**3) Claude Desktop yeniden başlatılır**

Config yalnızca açılışta okunur. Pencerenin kapatılması yeterli değildir; Cmd+Q ile tamamen kapatılıp
yeniden açılmalıdır.

**4) Denenir**

Araç listesinde "kubernetes" görünmelidir. Örneğin "cluster'daki namespace'leri listele" ya da "hangi
pod ne kadar CPU kullanıyor" sorulabilir. Daha fazla örnek `PROMPTS.md` içinde yer alır.

GUI hiç açılmadan, komut satırından kontrol edilmek istenirse:

```bash
./test-mcp.sh
```

## Denemelik ortam (demos/)

Boş bir cluster'da Claude'a sorulacak fazla bir şey bulunmaz. `demos/` altında birkaç örnek iş yükü yer
alır: CPU tüketen bir pod, RAM tutan bir pod, sürekli çöken (crashloop) bir pod ve normal bir nginx
deployment'ı. Kurulum için:

```bash
kubectl apply -f demos/playground.yaml
```

Ardından Claude'a "cpu-hog neden bu kadar CPU harcıyor" ya da "crashloop pod'u neden çöküyor, loglarına
bak" gibi sorular yöneltilerek MCP gerçek senaryolarla denenebilir. Ayrıntılar `demos/README.md`
içindedir. Temizlik için:

```bash
kubectl delete -f demos/playground.yaml
```

## Dikkat edilmesi gereken noktalar

**GUI uygulamaları kullanıcının PATH'ini görmez.** Claude Desktop bir GUI uygulaması olduğundan
terminaldeki PATH miras alınmaz; genelde yalnızca `/usr/bin:/bin:...` görülür. Bu nedenle config'te
`command` alanının tam yol (`/usr/local/bin/npx`) yazılması ve `env.PATH` içine node'un klasörünün
eklenmesi gerekir. Eklenmediğinde `env: node: No such file or directory` hatası alınır. npx yolu
`which npx` ile bulunabilir (Homebrew kullanılıyorsa `/opt/homebrew/bin/npx` olabilir).

**minikube portu değişir.** docker driver'da API server `127.0.0.1:<port>` üzerinden açılır ve bu port
her `minikube stop/start` işleminde değişir. Config canlı `~/.kube/config` dosyasına baktığından yeni
port server tarafından kendiliğinden okunur; ancak minikube yeniden başlatıldıysa Claude Desktop da
yeniden başlatılmalıdır, aksi hâlde eski port kullanılmaya devam edilir.

**Bu kurulum tam yetkilidir.** create, delete, scale işlemlerinin tamamı açıktır. Yalnızca okuma
istenirse args'a `--read-only` eklenir. Yerel deneme cluster'ı olduğundan bu durum önemsenmemiştir;
ancak gerçek bir cluster'da göz önünde bulundurulmalıdır.

## Güvenlik

kubeconfig ya da sertifikalar repoya konmaz; `.gitignore` bunları zaten dışlar. Repoda yalnızca örnek
config bulunur; gerçek kubeconfig `~/.kube/config` içinde kalır.

## Bir şeyler çalışmazsa

- Araçlar görünmüyorsa: Claude Desktop tam kapatılıp açıldı mı ve config geçerli bir JSON mu kontrol
  edilmelidir (`python3 -m json.tool` kullanılabilir).
- Boş sonuç geliyorsa: `minikube status` ve `kubectl get nodes` çalışıyor mu bakılmalıdır. minikube
  yeniden başlatıldıysa Claude Desktop da başlatılmalıdır.
- Loglar: `~/Library/Logs/Claude/mcp*.log`.

## Linkler

- kubernetes-mcp-server: https://github.com/containers/kubernetes-mcp-server
- MCP nedir: https://modelcontextprotocol.io
- minikube: https://minikube.sigs.k8s.io
