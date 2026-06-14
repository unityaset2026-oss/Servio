# Admin Dashboard Web Plan

Bu dokuman, Servio admin dashboard icin önerilen yapıyı tanımlar.

## Karar

Admin dashboard, mobil uygulamanin icine gomulmus bir ekran grubu olarak
degil, **ayri bir web uygulamasi** olarak gelistirilmeli.

En dogru kurgu:

- **Backend ortak**: Supabase, RLS, storage, edge function'lar
- **Frontend ayri**: admin web uygulamasi
- **Deploy ayri**: mobil app ve admin web farkli pipeline ile yayinlanir

Bu kararın nedeni:

- Admin panel web-odakli bir urun parcasi; tablo, filtre, bulk action, onay
  akisi ve detay inceleme ekranlari icin daha uygun bir yuzey ister.
- Mobil uygulamanin release dongusu ile admin panelin yayin dongusu birbirine
  baglanmamalidir.
- Admin yetkileri ve audit ihtiyaci, ayri bir uygulamayi daha guvenli ve
  yonetilebilir kilar.

## Onerilen Teknoloji Yelpazesi

### Onerilen ana secim

- **Next.js + TypeScript**
- **Supabase** auth, database ve storage
- **Tailwind CSS** veya benzeri utility-first stil sistemi
- **TanStack Query** benzeri veri senkronizasyon kati
- **React Hook Form** + validator katmani form agir is akislari icin

### Neden bu secim

- Next.js App Router, file-based routing, nested layout, loading ve error
  state'leri ile admin panel gibi uygulamalar icin uygun bir temel sunar.
- Supabase tarafinda RLS, admin panelin veri erisimini backend seviyesinde
  kilitlemek icin dogru modeldir.
- Web icin optimize edilmis bir stack, Flutter Web'e gore tablo ve form
  agir ekranlarda daha rahat gelistirilir.


## Repo Yapisi

Mevcut repo icinde en temiz kurgu:

```text
apps/
  mobile/        # mevcut Flutter uygulamasi
  admin-web/     # yeni Next.js admin uygulamasi
supabase/        # ortak schema, RLS, edge functions
docs/            # ortak plan ve teknik dokumanlar
```

Eger mevcut repo henuz monorepo'ya donusmeyecekse, admin uygulamasi ayrik bir
repo olarak da tutulabilir. Fakat ilk tercih, ortak backend ve ortak dokuman
kalarak tek monorepo mantigi ile gitmektir.

## Guvenlik ve Yetkilendirme

Admin panelde sadece UI seviyesinde role kontrolu yeterli degildir.

Gerekenler:

- `profiles.role` veya esdeger alan uzerinden admin rol modeli
- Next.js tarafinda route guard
- Supabase RLS ile tablo seviyesinde kisitlama
- Privileged isler icin service role'yi client tarafina tasimadan edge
  function veya server-side handler kullanimi
- Audit log tutulmasi

Admin panelde su model kullanilmali:

- **Read-only listeler**: admin yetkili kullanici + RLS
- **Onay/red/kapatma gibi aksiyonlar**: server-side islem
- **Hassas isler**: edge function veya server action

## Ilk Moduller

### 1. Dashboard Home

Gosterilecek temel metrikler:

- toplam kullanici
- toplam provider basvurusu
- onay bekleyen provider sayisi
- toplam job
- toplam transaction
- acik refund request sayisi

### 2. Provider Onay Akisi

Screens:

- pending provider list
- provider detail
- document viewer
- approve / reject / request revision actions

Data:

- provider profile
- attached documents
- profile completion status
- verification status

### 3. Job Yonetimi

Screens:

- job list
- job detail
- status timeline
- image preview

Actions:

- inceleme
- gerekirse moderation notu ekleme
- supheli kayitlari islemler icin isaretleme

### 4. Transaction ve Refund Yonetimi

Screens:

- transaction list
- transaction detail
- refund request list
- refund detail

Actions:

- refund onay/red
- processed durumuna alma
- admin note girme

### 5. Kullanici Yonetimi

Screens:

- user list
- user detail
- provider/customer ayrimi
- gerekirse account freeze / reactivate

### 6. Audit ve Log

Admin aksiyonlari icin temel audit kaydi gerekir:

- kim
- ne zaman
- hangi kayit uzerinde
- hangi aksiyonu aldi
- not

## Teknik Uygulama Sirasi

### Faz A: Scaffold ve Auth

- `admin-web` uygulamasini olustur
- admin login akisini bagla
- role guard ekle
- protected layout kur

Kabul kriteri:

- admin olmayan kullanici panoya giremez
- login olmayan kullanici login ekranina gider

### Faz B: Dashboard ve Provider Review

- dashboard metric kartlari
- pending provider listesi
- provider detay ve belge goruntuleme
- approve / reject / revision aksiyonlari

Kabul kriteri:

- admin provider basvurusunu inceleyip sonuclandirabilir
- karar database'e yazilir
- audit log olusur

### Faz C: Jobs ve Transactions

- job list/detail
- transaction list/detail
- refund request ekranlari

Kabul kriteri:

- operasyon ekibi problemli kayitlari gorebilir
- transaction ve refund islemleri izlenebilir

### Faz D: Stabilizasyon

- filtreleme ve pagination
- loading/empty/error states
- test coverage
- deploy pipeline

Kabul kriteri:

- admin dashboard gercek veriyle calisir
- temel senaryolar testlerle korunur

## Baslangic Kapsami

Ilk sprintte sadece su yuzeyleri acmak yeterli:

1. Admin login
2. Dashboard summary
3. Pending provider list
4. Provider detail + document preview
5. Approve / reject aksiyonlari

Bu kapsam, admin panelin is degerini en hizli sekilde uretir.

## Not

Bu plan, mevcut Flutter mobil uygulamayi degistirmeyi hedeflemez.
Mobil app yerinde kalir, admin panel ise web uygulamasi olarak ayrilir.
