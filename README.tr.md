# quietbox-dpi.github.io

[English](README.md) · Türkçe · [Русский](README.ru.md)

quietbox'ın web sitesi: <https://quietbox-dpi.github.io>. Türkçe, İngilizce ve Rusça tek bir sayfa,
[Astro](https://astro.build) ile yapıldı.

## Çalıştırma

Node.js 22.23.4 veya üstü gerekir.

```sh
npm install
npm run dev
```

`npm run build` bitmiş siteyi `dist/` içine yazar. `main` dalına gönderilen her değişiklik siteyi yayımlar.

## Ne nerede

- `src/text`: bütün metinler, her dil için bir dosya. Yazım veya çeviri hatası düzeltmek için yalnızca burası yeter.
- `src/pages/[...lang].astro`: sayfanın kendisi, bütün dillerde aynı.
- `src/style.css`: görünüm ve animasyonlar; masaüstü uygulamasını izler.
- `src/motion.js`: eski tarayıcıların yalnızca CSS ile yapamadığı animasyonlar.
- `public/app-*.webp`: uygulamanın her dilde koyu ve açık ekran görüntüleri.
- `public/embed-*.png`: sohbet uygulamalarının bağlantının altında gösterdiği resimler.
- `public/install/linux.sh`: Linux kurulum komutu bunu ve `public/icon.png` dosyasını indirir. Yerlerini değiştirmeyin.

## Bilmeniz gerekenler

- Yeni sürümde sayfanın başındaki `version` değerini değiştirin. İndirme bağlantıları onu izler, ama düğmelerin yanındaki dosya boyutlarını da kontrol edin.
- Bir metni değiştirdiğinizde üç dilde de değiştirin.
- Sayfa JavaScript olmadan da çalışmalı. JavaScript yalnızca ziyaretçinin dili, açık/koyu tema düğmesi ve bazı animasyonlar için var.
- Sayfanın altında yazdığı gibi, çerez ve takipçi yok.
