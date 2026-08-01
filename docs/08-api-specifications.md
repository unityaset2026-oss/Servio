# Repository/API Spesifikasyonları

## Genel Yapı

Flutter tarafında feature'lar `Repository` sınıfları üzerinden veri erişimi yapar. Bu dokümandaki `XxxService` adları API sözleşmesini anlatır; uygulama içinde karşılığı `features/<feature>/data/xxx_repository.dart` dosyasıdır.

```dart
class XxxRepository {
  final SupabaseClient _supabase;
  XxxRepository(this._supabase);

  Future<T> methodName(parameters) async { ... }
  Stream<List<T>> streamMethod(parameters) { ... }
}
```

---

## 1. AuthService

```dart
class AuthService {
  final SupabaseClient _supabase;
  AuthService(this._supabase);

  /// Telefon numarasına OTP gönderir
  /// [phone] format: +905551234567
  Future<void> signInWithPhone(String phone);

  /// OTP kodunu doğrular
  Future<AuthResponse> verifyOTP(String phone, String token);

  /// E-posta ile kayıt/giriş
  Future<AuthResponse> signInWithEmail(String email, String password);

  /// Google OAuth ile giriş başlatır
  Future<void> signInWithGoogle();

  /// Apple Sign-In ile giriş başlatır
  Future<void> signInWithApple();

  /// KVKK, Kullanıcı Sözleşmesi vb. onayları kaydeder
  Future<void> acceptLegalConsent({
    required String profileId,
    required String consentType,
    required String documentVersion,
  });

  /// Oturum durumunu dinler
  Stream<AuthState> get authStateChanges;

  /// Mevcut kullanıcı
  User? get currentUser;

  /// Çıkış yapar
  Future<void> signOut();
}
```

---

## 2. ProfileService

```dart
class ProfileService {
  final SupabaseClient _supabase;
  ProfileService(this._supabase);

  /// Profil oluşturur (kayıt sonrası)
  Future<Profile> createProfile(Profile profile);

  /// Profil getirir
  Future<Profile> getProfile(String userId);

  /// Profil günceller
  Future<Profile> updateProfile(String userId, Map<String, dynamic> updates);

  /// Avatar yükler
  Future<String> uploadAvatar(String userId, File imageFile);

  /// Hizmet veren profili oluşturur
  Future<ProviderProfile> createProviderProfile(ProviderProfile profile);

  /// Hizmet veren profilini getirir
  Future<ProviderProfile> getProviderProfile(String providerId);

  /// Hizmet veren profilini günceller
  Future<ProviderProfile> updateProviderProfile(String providerId, Map<String, dynamic> updates);

  /// Profil kurulumu ve hizmet veren başvuru durumunu getirir
  Future<ProfileSetupStatus> loadProfileSetupStatus(String profileId);

  /// Revizyon istenen hizmet veren başvurusunu tekrar admin incelemesine gönderir
  Future<ProviderProfile> resubmitProviderApplication(String providerId);

  /// Kurumsal profil oluşturur
  Future<CorporateProfile> createCorporateProfile(CorporateProfile profile);

  /// Kurumsal profili getirir
  Future<CorporateProfile?> getCorporateProfile(String profileId);

  /// Kurumsal profili günceller
  Future<CorporateProfile> updateCorporateProfile(String profileId, Map<String, dynamic> updates);

  /// Hizmet veren evrakı yükler
  Future<ProviderDocument> uploadProviderDocument({
    required String providerId,
    required String documentType,
    required File file,
  });
}
```

---

### Hizmet Veren Başvuru Sözleşmesi

Hizmet veren profil kurulumu tamamlandıktan sonra kullanıcı admin onayı bekleyen bir
başvuru durumuna alınır. Client bu duruma göre ekran ve yetki davranışını belirler;
nihai yetki kontrolü Supabase RLS ve güvenli Edge Function/RPC kontrollerinde kalır.

```dart
enum ProviderVerificationStatus {
  pending,
  approved,
  needsRevision,
  rejected,
}

class ProfileSetupStatus {
  final bool hasProfile;
  final bool hasProviderProfile;
  final bool hasCorporateProfile;
  final ProviderVerificationStatus? providerVerificationStatus;
  final String? verificationNote;
}
```

| Durum | Route Davranışı | Yetki Davranışı |
|---|---|---|
| `pending` | Hizmet veren durum ekranı | Teklif verme, public liste görünürlüğü ve acil çağrı kabulü kapalı |
| `approved` | Hizmet veren ana sayfası | Hizmet veren işlevleri açık |
| `needsRevision` | Profil kurulum/düzenleme ekranı | Eksik alanlar düzeltilip tekrar gönderilebilir |
| `rejected` | Red/destek yönlendirme ekranı | Hizmet veren işlevleri kapalı |

Mevcut şemada yalnızca `provider_profiles.is_verified` varsa geçici eşleme:

- `is_verified = false` -> `pending`
- `is_verified = true` -> `approved`

`needsRevision` ve `rejected` için hedef şema `provider_profiles.verification_status`,
`verification_note`, `verified_at` ve `verified_by` alanlarını içermelidir.

---

## 3. CategoryService

```dart
class CategoryService {
  final SupabaseClient _supabase;
  CategoryService(this._supabase);

  /// Tüm kategorileri getirir
  Future<List<Category>> getCategories({String? audienceScope});

  /// Ana kategorileri getirir (parent_id == null)
  Future<List<Category>> getParentCategories();

  /// Alt kategorileri getirir
  Future<List<Category>> getSubCategories(String parentId);

  /// Slug ile kategori getirir
  Future<Category> getCategoryBySlug(String slug);

  /// Admin kategori oluşturur
  Future<Category> createCategory(Category category);

  /// Admin kategori günceller
  Future<Category> updateCategory(String categoryId, Map<String, dynamic> updates);
}
```

---

## 4. JobService

```dart
class JobService {
  final SupabaseClient _supabase;
  JobService(this._supabase);

  /// Talep oluşturur
  Future<Job> createJob(Job job);

  /// Müşterinin taleplerini getirir
  Future<List<Job>> getCustomerJobs(String customerId);

  /// Müşterinin aktif taleplerini getirir
  Future<List<Job>> getActiveCustomerJobs(String customerId);

  /// Müşterinin geçmiş taleplerini getirir
  Future<List<Job>> getCompletedCustomerJobs(String customerId);

  /// Hizmet veren için açık talepler getirir (kategori + lokasyon filtreli)
  Future<List<Job>> getAvailableJobs({
    required String categoryId,
    String? city,
    List<String>? districts,
    bool urgentOnly = false,
  });


  /// Talep detayını getirir
  Future<Job> getJobById(String jobId);

  /// Talep durumunu günceller
  Future<void> updateJobStatus(String jobId, JobStatus status);

  /// Full-text arama
  Future<List<Job>> searchJobs(String query);

  /// Acil talepleri getirir
  Future<List<Job>> getUrgentJobs(String categoryId);

  /// Acil servis çağrısı oluşturur
  Future<Job> createEmergencyJob({
    required String customerId,
    required String categoryId,
    required double latitude,
    required double longitude,
    required String address,
    double radiusKm = 5,
    String? description,
    List<File> media = const [],
  });

  /// Hizmet verene yakın acil çağrıları getirir
  Future<List<Job>> getNearbyEmergencyJobs({
    required String providerId,
    required double latitude,
    required double longitude,
    double radiusKm = 5,
  });

  /// Talebe ait görselleri yükler
  Future<List<String>> uploadJobImages(String jobId, List<File> images);

  /// Talep akışını dinler (realtime)
  Stream<List<Job>> streamCustomerJobs(String customerId);
}
```

---

## 5. EmergencyDispatchService

```dart
class EmergencyDispatchService {
  final SupabaseClient _supabase;
  EmergencyDispatchService(this._supabase);

  /// Acil çağrı için uygun hizmet verenleri mesafe/kategori/müsaitlik ile bulur
  Future<List<ProviderProfile>> findEligibleProviders({
    required String jobId,
    required String categoryId,
    required double latitude,
    required double longitude,
    double radiusKm = 5,
  });

  /// Uygun hizmet verenlere push notification tetikler
  Future<void> notifyEligibleProviders(String jobId);

  /// Hizmet veren acil çağrıyı kabul eder
  Future<Offer> acceptEmergencyCall({
    required String jobId,
    required String providerId,
    required double price,
    String? note,
  });

  /// Acil çağrının anlık durumunu dinler
  Stream<Job> streamEmergencyJob(String jobId);
}
```

---

## 6. OfferService

```dart
class OfferService {
  final SupabaseClient _supabase;
  OfferService(this._supabase);

  /// Teklif verir (legacy/model tabanlı kullanım)
  Future<Offer> createOffer(Offer offer);

  /// Teklif verir (Map üzerinden, server-generated ID için; RPC olmayan kullanımda dikkatli kullanılmalı)
  Future<Offer> createOfferFromMap(Map<String, dynamic> data);

  /// Teklif verir (Atomic RPC: offer insert + gerekirse job status update)
  Future<Offer> createOfferForJob({
    required String jobId,
    required String providerId,
    required double price,
    String? description,
    String? estimatedDuration,
  });

  /// Talebe gelen teklifleri getirir
  Future<List<Offer>> getOffersForJob(String jobId);

  /// Hizmet verenin tekliflerini getirir
  Future<List<Offer>> getProviderOffers(String providerId);

  /// Belirli bir iş için hizmet verenin teklifini getirir
  Future<Offer?> getProviderOfferForJob({required String jobId, required String providerId});

  /// Teklif detayını getirir
  Future<Offer> getOfferById(String offerId);

  /// Teklif durumunu günceller (reject/cancel)
  Future<void> updateOfferStatus(String offerId, OfferStatus status);

  /// Teklifi kabul eder (Atomic RPC: diğer teklifleri reddeder, iş durumunu günceller)
  Future<Offer> acceptOffer(String offerId);
}
```

---

## 7. AppointmentService

```dart
class AppointmentService {
  final SupabaseClient _supabase;
  AppointmentService(this._supabase);

  /// Randevu oluşturur
  Future<Appointment> createAppointment(Appointment appointment);

  /// Müşterinin randevularını getirir
  Future<List<Appointment>> getCustomerAppointments(String customerId);

  /// Hizmet verenin randevularını getirir
  Future<List<Appointment>> getProviderAppointments(String providerId);

  /// Yaklaşan randevuları getirir
  Future<List<Appointment>> getUpcomingAppointments(String userId, String role);

  /// Geçmiş randevuları getirir
  Future<List<Appointment>> getPastAppointments(String userId, String role);

  /// Randevu durumunu günceller
  Future<void> updateAppointmentStatus(String appointmentId, AppointmentStatus status);

  /// Randevuyu iptal eder
  Future<void> cancelAppointment(String appointmentId, String cancelledBy);
}
```

---

## 8. MessageService

```dart
class MessageService {
  final SupabaseClient _supabase;
  MessageService(this._supabase);

  /// Konuşma oluşturur/var olanı getirir
  Future<Conversation> getOrCreateConversation({
    required String jobId,
    required String customerId,
    required String providerId,
  });

  /// Kullanıcının konuşmalarını getirir
  Future<List<Conversation>> getConversations(String userId);

  /// Konuşma detayını getirir
  Future<Conversation> getConversation(String conversationId);

  /// Mesaj gönderir
  Future<Message> sendMessage({
    required String conversationId,
    required String senderId,
    String? text,
    String? imageUrl,
  });

  /// Konuşmadaki mesajları getirir (sayfalama)
  Future<List<Message>> getMessages(String conversationId, {int limit = 50, int offset = 0});

  /// Mesajları realtime dinler
  Stream<List<Message>> streamMessages(String conversationId);

  /// Okundu işaretle
  Future<void> markAsRead(String conversationId, String userId);

  /// Okunmamış mesaj sayısı
  Future<int> getUnreadCount(String userId);

  /// Görsel yükle
  Future<String> uploadChatImage(String conversationId, File image);
}
```

---

## 9. ReviewService

```dart
class ReviewService {
  final SupabaseClient _supabase;
  ReviewService(this._supabase);

  /// Değerlendirme oluşturur
  Future<Review> createReview(Review review);

  /// Hizmet verenin değerlendirmelerini getirir
  Future<List<Review>> getProviderReviews(String providerId);

  /// Değerlendirme yapılabilir mi kontrolü
  Future<bool> canReview(String jobId, String userId);

  /// Kullanıcının yaptığı değerlendirmeler
  Future<List<Review>> getUserReviews(String userId);

  /// Hizmet verenin ortalama puanı
  Future<double> getProviderRating(String providerId);
}
```

---

## 10. NotificationService

```dart
class NotificationService {
  final SupabaseClient _supabase;
  NotificationService(this._supabase);

  /// FCM token'ını kaydet
  Future<void> registerFCMToken(String profileId, String fcmToken, String platform);

  /// Bildirimleri getirir
  Future<List<NotificationItem>> getNotifications(String profileId);

  /// Okunmamış bildirim sayısı
  Future<int> getUnreadNotificationCount(String profileId);

  /// Bildirimi okundu işaretle
  Future<void> markAsRead(String notificationId);

  /// Tüm bildirimleri okundu işaretle
  Future<void> markAllAsRead(String profileId);

  /// FCM'den gelen bildirimi işle
  Future<void> handleFCMMessage(RemoteMessage message);
}
```

---

## 11. StorageService (Cloudflare R2)

```dart
class StorageService {
  final SupabaseClient _supabase;
  StorageService(this._supabase);

  /// Edge Function'dan R2 signed upload URL alır
  Future<Map<String, dynamic>> createSignedUploadUrl({
    required String entityType,
    required String entityId,
    required String fileName,
    required String contentType,
    required int sizeBytes,
  });

  /// Avatar yükle
  Future<String> uploadAvatar(String userId, File file);

  /// Talep görseli yükle
  Future<List<String>> uploadJobImages(String jobId, List<File> files);

  /// Portfolyo görseli yükle
  Future<String> uploadPortfolioImage(String providerId, File file);

  /// Sohbet görseli yükle
  Future<String> uploadChatImage(String conversationId, File file);

  /// Dosya sil
  Future<void> deleteFile(String objectKey);

  /// R2 public URL al
  String getPublicUrl(String objectKey);
}
```

---

## 12. LocationService

```dart
class LocationService {
  final SupabaseClient _supabase;
  LocationService(this._supabase);

  /// İş veya acil servis için canlı konum günceller
  Future<void> updateLiveLocation({
    required String jobId,
    required String profileId,
    required double latitude,
    required double longitude,
    double? heading,
    double? speed,
    double? accuracy,
  });

  /// İşe ait canlı konumu dinler
  Stream<List<LiveLocation>> streamLiveLocations(String jobId);

  /// İki koordinat arası mesafe hesaplar
  Future<double> calculateDistanceKm({
    required double fromLatitude,
    required double fromLongitude,
    required double toLatitude,
    required double toLongitude,
  });
}
```

---

## 13. PaymentService

```dart
class PaymentService {
  final SupabaseClient _supabase;
  PaymentService(this._supabase);

  /// Kartla ödeme başlat (Edge Function üzerinden İyzico'ya gider)
  Future<Map<String, dynamic>> createPayment({
    required String jobId,
    required String offerId,
    required String customerId,
    required String providerId,
    required double amount,
    required String cardHolderName,
    required String cardNumber,
    required String expireMonth,
    required String expireYear,
    required String cvc,
  });

  /// 3D Secure başlat (Edge Function HTML form döndürür)
  Future<String> initThreeDSPayment({
    required String jobId,
    required double amount,
    required String cardHolderName,
    required String cardNumber,
    required String expireMonth,
    required String expireYear,
    required String cvc,
    required String callbackUrl,
  });

  /// Hizmet verene ödeme aktar (admin/iş tamamlanınca)
  Future<void> transferToProvider(String transactionId);

  /// Ödemeyi iade et
  Future<void> refundPayment({
    required String transactionId,
    required String reason,
  });

  /// Alt işletme oluştur (hizmet veren kaydı sırasında)
  Future<Map<String, dynamic>> createSubMerchant({
    required String providerId,
    required String name,
    required String email,
    required String gsmNumber,
    required String iban,
    required String identityNumber,
    required String address,
  });

  /// Kullanıcının ödemelerini getir
  Future<List<Transaction>> getTransactions(String userId, String role);

  /// İşe ait ödemeyi getir
  Future<Transaction?> getTransactionByJobId(String jobId);

  /// Kategori/kullanıcı bazlı geçerli komisyon oranını getirir
  Future<double> getEffectiveCommissionRate({
    String? categoryId,
    String? profileId,
  });
}
```

---

## 14. AdminService

```dart
class AdminService {
  final SupabaseClient _supabase;
  AdminService(this._supabase);

  /// Giriş yapan kullanıcının admin rolünü doğrular
  Future<bool> isCurrentUserAdmin();

  /// Dashboard özet metrikleri
  Future<Map<String, dynamic>> getDashboardStats();

  /// Kullanıcı yönetimi
  Future<List<Profile>> getUsers({String? role, bool? isActive});
  Future<void> updateUserStatus(String userId, bool isActive);

  /// Hizmet veren doğrulama
  Future<List<ProviderProfile>> getPendingProviders();
  Future<ProviderApplicationDetail> getProviderApplicationDetail(String providerId);
  Future<void> approveProviderApplication(String providerId, {String? note});
  Future<void> rejectProviderApplication(String providerId, {required String note});
  Future<void> requestProviderRevision(String providerId, {required String note});
  Future<void> verifyProvider(String providerId, bool isVerified);
  Future<List<ProviderDocument>> getProviderDocuments(String providerId);
  Future<void> reviewProviderDocument(String documentId, bool isApproved, {String? note});

  /// Talep ve kategori yönetimi
  Future<List<Job>> getAllJobs({JobStatus? status});
  Future<void> updateCategory(String categoryId, Map<String, dynamic> updates);

  /// Ödeme/iade yönetimi
  Future<List<Map<String, dynamic>>> getTransactions();
  Future<List<Map<String, dynamic>>> getRefundRequests();
  Future<List<Dispute>> getDisputes({String? status});
  Future<void> resolveDispute(String disputeId, String resolution, {String? adminNote});

  /// Komisyon yönetimi
  Future<List<CommissionRule>> getCommissionRules();
  Future<CommissionRule> createCommissionRule(CommissionRule rule);
  Future<void> updateCommissionRule(String ruleId, Map<String, dynamic> updates);

  /// Yorum moderasyonu
  Future<void> deleteReview(String reviewId);
}
```

---

## 15. DisputeService

```dart
class DisputeService {
  final SupabaseClient _supabase;
  DisputeService(this._supabase);

  /// Kullanıcı veya hizmet veren itiraz açar
  Future<Dispute> createDispute({
    required String jobId,
    String? transactionId,
    required String openedBy,
    required String reason,
    String? description,
  });

  /// Kullanıcının taraf olduğu itirazları getirir
  Future<List<Dispute>> getUserDisputes(String profileId);

  /// İşe ait itirazı getirir
  Future<Dispute?> getDisputeByJobId(String jobId);
}
```

---

## 16. SearchService

```dart
class SearchService {
  final SupabaseClient _supabase;
  SearchService(this._supabase);

  /// Hizmet veren ara (full-text + filtreler)
  Future<List<ProviderProfile>> searchProviders({
    String? query,
    String? categoryId,
    String? city,
    String? district,
    double? minRating,
    int? minExperience,
    int? minJobs,
    String? sortBy, // rating, jobs, experience
  });

  /// Talep ara
  Future<List<Job>> searchJobs(String query);

  /// Bölgedeki hizmet verenleri getir
  Future<List<ProviderProfile>> getProvidersByLocation({
    required double latitude,
    required double longitude,
    double radiusKm = 10,
    String? categoryId,
  });
}
```

---

## Provider Yapısı (Riverpod)

```dart
// Temel Supabase provider'ı
final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  return Supabase.instance.client;
});

// Auth state provider'ı
final authStateProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final supabase = ref.read(supabaseClientProvider);
  return AuthNotifier(AuthService(supabase));
});

// Profil provider'ı
final profileProvider = FutureProvider.family<Profile, String>((ref, userId) {
  final supabase = ref.read(supabaseClientProvider);
  return ProfileService(supabase).getProfile(userId);
});

// Kategoriler provider'ı
final categoriesProvider = FutureProvider<List<Category>>((ref) {
  final supabase = ref.read(supabaseClientProvider);
  return CategoryService(supabase).getCategories();
});

// vs...
```

---

## Hata Yönetimi

```dart
class AppException implements Exception {
  final String message;
  final String? code;
  AppException(this.message, {this.code});

  @override
  String toString() => 'AppException: $message ($code)';
}

// Servislerde kullanımı:
try {
  final response = await _supabase.from('jobs').insert(job.toJson()).select().single();
  return Job.fromJson(response);
} on PostgrestException catch (e) {
  throw AppException(e.message, code: e.code);
} on AuthException catch (e) {
  throw AppException(e.message, code: 'auth_error');
} catch (e) {
  throw AppException('Beklenmeyen bir hata oluştu');
}
```
