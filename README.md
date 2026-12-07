# LuckyDoki Mobile (`luckydoki_mobile`)

> **Material 3 기반 핸드메이드 이커머스 모바일 애플리케이션 (Flutter)**  
> 웹 프론트엔드(`luckydoki-user`)의 브랜드 아이덴티티(`#00DE90` 민트)와 UI/UX를 모바일 환경에 맞게 재구성하고, Spring Boot 백엔드(`luckydoki-api`)와 연동한 크로스 플랫폼 앱입니다.

---

## 목차

- [프로젝트 목표](#프로젝트-목표)
- [✨ 주요 기능](#-주요-기능)
- [기술 스택](#기술-스택)
- [개발 환경 설정](#개발-환경-설정)
- [프로젝트 구조](#프로젝트-구조)
- [시스템 아키텍쳐](#시스템-아키텍쳐)
- [🔍 플로우 설명](#-플로우-설명)

---

## 프로젝트 목표

1. **브랜드 일관성 & 모바일 최적화 UI/UX**
   - `luckydoki-user`의 핵심 디자인 토큰(민트 메인 컬러 `#00DE90`, `BEST`/`NEW`/`EVENT` 배지, 평점/찜 아이콘, 라이트·다크 모드)을 **Material 3** 위젯 시스템으로 구현합니다.
   - 5탭 하단 네비게이션(`홈`, `카테고리`, `검색`, `커뮤니티`, `마이`)과 상세/결제 전용 풀스크린 라우팅을 분리하여 직관적인 탐색 동선을 제공합니다.
2. **모바일 전용 JWT 인증 & 안정적인 네트워크 계층**
   - `clientType=mobile` 기반 Access Token / `Refresh-Token` 헤더 자동 갱신(`Dio` 인터셉터) 및 `FlutterSecureStorage` 암호화 저장을 적용합니다.
   - JPA DTO와 Elasticsearch 검색 DTO 간 타입 차이(`id` 문자열/정수, `uploadFileNames` 공백 구분 문자열 등)를 방어적으로 파싱합니다.
3. **단계별 구현 범위**

| 단계 | 범위 | 상태 |
| :--- | :--- | :--- |
| **Phase 1** | 홈, 3단계 카테고리, 통합 검색, 상품 상세, 작가 샵 | 구현 완료 |
| **Phase 2** | 모바일 로그인/회원가입, 장바구니, 쿠폰 주문서, 마이페이지(주문/찜/리뷰/알림/프로필/입점신청/다크모드) | 구현 완료 |
| **Phase 3** | 커뮤니티 무한스크롤 피드, 게시글 상세/댓글, 멀티 이미지 업로드 & 작품 태깅 글쓰기 | 구현 완료 |
| **Phase 4** | Toss Payments WebView, 카카오/구글 OAuth2, STOMP 1:1 채팅, AI 챗봇, FCM 푸시 | 예정 |

---

## ✨ 주요 기능

### Phase 1 — 쇼핑 & 탐색
- **홈 피드 (`HomeScreen`)**: 이벤트 배너 자동 슬라이드 캐러셀(`PageView` + `SmoothPageIndicator`), 원형 빠른 카테고리 메뉴, AI 맞춤 추천 / BEST / NEW / 50%+ 특가 / 최근 본 작품 섹션, Pull-to-Refresh, 알림/장바구니 배지.
- **카테고리 (`CategoryScreen`)**: 대 → 중 → 소 3단계 카테고리 드릴다운, 추천순/인기순/낮은가격순/할인율순 정렬, 2열 상품 그리드.
- **통합 검색 (`SearchScreen`)**: 인기 검색어 칩, `SharedPreferences` 기반 최근 검색어 저장/삭제, 작품 & 커뮤니티 2개 탭 검색 결과.
- **작품 상세 & 샵 (`ProductDetailScreen`, `ShopDetailScreen`)**: 이미지 갤러리 슬라이더, 태그 검색 연동, 리뷰 목록 및 리뷰 쓰기, 수량 선택 바텀시트(장바구니 담기 / 바로 구매), 작가 샵 작품·커뮤니티 탭 및 샵 찜하기.

### Phase 2 — 인증 / 주문 / 마이페이지
- **인증 (`LoginScreen`, `RegisterScreen`)**: 이메일 로그인(`user1@test.com` / `seller1@test.com`, 테스트 비밀번호 `Password123!` 원클릭 입력 지원), 이메일 중복확인/휴대폰 인증 회원가입.
- **장바구니 & 주문 (`CartScreen`, `OrderCheckoutScreen`)**: 전체/개별 선택, 수량 스텝퍼(`changeQty`), 선택 삭제, 보유 쿠폰 최소 주문 금액 검증 및 적용 주문 생성(`POST /api/order`).
- **마이페이지 (`MyPageScreen`)**: 프로필 카드, 4종 퀵 메뉴(주문내역/쿠폰/찜 목록/내 리뷰), 알림함, 다크 모드 토글, 프로필 수정(이미지 멀티파트 업로드), 작가(셀러) 입점 신청, 로그아웃.

### Phase 3 — 커뮤니티
- **커뮤니티 피드 (`CommunityListScreen`)**: 페이지네이션 무한 스크롤, 키워드 검색, 태그된 작품 미리보기 카드, 글쓰기 FAB.
- **상세 & 댓글 (`CommunityDetailScreen`)**: 다중 이미지 캐러셀, 태그된 작품 바로가기, 댓글 작성/삭제, 본인 게시글 삭제.
- **글쓰기 (`CommunityAddScreen`)**: `image_picker` 다중 이미지 첨부, 해시태그 입력, 작품 선택 모달을 통한 작품 태깅 업로드(`POST /api/community` 멀티파트).

---

## 기술 스택

### Mobile (`luckydoki_mobile`)

| 구분 | 기술 / 패키지 | 버전 / 용도 |
| :--- | :--- | :--- |
| **Framework & Language** | Flutter / Dart | `Flutter 3.47.5` / `Dart ^3.13.4` (Material 3) |
| **상태 관리** | `flutter_riverpod` | `^2.6.1` 전역 인증, 장바구니, 찜, 테마 상태 관리 |
| **라우팅** | `go_router` | `^14.8.1` `StatefulShellRoute.indexedStack` 5탭 및 딥링크 |
| **네트워크** | `dio` | `^5.8.0` REST API 통신, 멀티파트 업로드, JWT 리프레시 인터셉터 |
| **로컬/보안 저장소** | `flutter_secure_storage`, `shared_preferences` | `^9.2.4` JWT 토큰 암호화 저장 / `^2.5.2` 다크모드·검색기록 |
| **이미지 & UI** | `cached_network_image`, `shimmer`, `smooth_page_indicator` | MinIO 이미지 캐싱, 스켈레톤 로딩, 캐러셀 인디케이터 |
| **미디어 & 유틸** | `image_picker`, `intl` | 갤러리 단일/다중 사진 선택, 원화(`#,###원`)·날짜 포맷 |

### Backend & Infra (`luckydoki-api`)

| 구분 | 구성 요소 | 역할 |
| :--- | :--- | :--- |
| **API Server** | Spring Boot (`localhost:8080` / 에뮬레이터 `10.0.2.2:8080`) | REST API, Spring Security + Mobile JWT 인증 |
| **Databases** | MySQL, MongoDB, Redis | 핵심 도메인 RDB, 알림/채팅, Refresh Token 및 캐시 |
| **Search & Storage** | Elasticsearch, MinIO (`luckydoki` 버킷) | 상품/커뮤니티 검색, `/api/image/view2/{fileName}` 이미지 서빙 |
| **Messaging** | Kafka (KRaft) | 비동기 이벤트(알림/색인) 처리 |

---

## 개발 환경 설정

### 1. 사전 준비
1. **Flutter SDK**: `3.47.x` 이상 (`flutter doctor` 확인)
2. **Android SDK & x86_64 에뮬레이터**: Android 32+ `x86_64` AVD (`CallPeer_Test` 등)
3. **백엔드 실행**: `luckydoki-api` Docker Compose (`spring-app-api`, `mysql`, `redis`, `elasticsearch`, `minio`, `kafka` 등)가 `localhost:8080`에서 실행 중이어야 합니다.
   ```bash
   cd ../luckydoki-api
   ./run.sh --init-db
   ```

### 2. 모바일 프로젝트 설치 및 테스트
```powershell
cd C:\web-study\web-development\luckydoki-shop\luckydoki_mobile

# 패키지 설치
flutter pub get

# 정적 분석 & 단위/위젯 테스트
flutter analyze
flutter test
```

### 3. Android 에뮬레이터 실행
```powershell
# 1) x86_64 Android 에뮬레이터 부팅
flutter emulators --launch CallPeer_Test

# 2) 연결된 디바이스 확인 (emulator-5554)
flutter devices

# 3) 에뮬레이터 실행 (Android는 자동으로 http://10.0.2.2:8080 연결)
flutter run -d emulator-5554
```
- 실기기나 별도 호스트를 연결할 경우 `--dart-define=API_URL=http://<HOST_IP>:8080` 옵션을 전달합니다.
- Android 로컬 HTTP 통신을 위해 [AndroidManifest.xml](file:///C:/web-study/web-development/luckydoki-shop/luckydoki_mobile/android/app/src/main/AndroidManifest.xml)에 `android:usesCleartextTraffic="true"`가 설정되어 있습니다.

### 4. 테스트 계정
| 구분 | 이메일 | 비밀번호 |
| :--- | :--- | :--- |
| **일반 회원** | `user1@test.com` ~ `user10@test.com` | `Password123!` |
| **작가(셀러)** | `seller1@test.com` ~ `seller10@test.com` | `Password123!` |

---

## 프로젝트 구조

```text
luckydoki_mobile/
├── android/
│   └── app/src/main/AndroidManifest.xml      # INTERNET 권한 및 usesCleartextTraffic 설정
├── lib/
│   ├── main.dart                             # ProviderScope & MaterialApp.router 진입점
│   ├── core/
│   │   ├── config/app_env.dart               # 플랫폼별 API_URL & MinIO 이미지 URL 인코더
│   │   ├── network/dio_client.dart           # Dio 설정 & Refresh-Token 자동 갱신 인터셉터
│   │   ├── router/app_router.dart            # GoRouter 5탭 쉘 및 상세/폼 라우트
│   │   ├── storage/token_storage.dart        # FlutterSecureStorage 토큰/세션 저장
│   │   ├── theme/
│   │   │   ├── app_theme.dart                # Material 3 Light/Dark 테마 및 디자인 토큰
│   │   │   └── theme_provider.dart           # SharedPreferences 다크모드 상태
│   │   ├── utils/
│   │   │   ├── formatters.dart               # 원화/날짜 포맷 & 방어적 JSON 파서
│   │   │   └── like_helper.dart              # 비로그인 가드 찜 토글 헬퍼
│   │   └── widgets/
│   │       ├── lucky_image.dart              # CachedNetworkImage + Shimmer + 폴백 위젯
│   │       ├── main_shell.dart               # 5탭 NavigationBar 쉘
│   │       ├── product_card.dart             # 가로/그리드 공용 상품 카드(배지/할인/찜/평점)
│   │       ├── shimmer_loading.dart          # 배너/리스트/그리드 스켈레톤
│   │       └── state_views.dart              # 빈 상태 및 에러 재시도 뷰
│   ├── models/                               # 13개 도메인 DTO 모델
│   │   ├── cart_item_model.dart
│   │   ├── category_model.dart
│   │   ├── comment_model.dart
│   │   ├── community_model.dart
│   │   ├── coupon_model.dart
│   │   ├── event_model.dart
│   │   ├── like_models.dart
│   │   ├── member_model.dart
│   │   ├── notification_model.dart
│   │   ├── order_model.dart
│   │   ├── product_model.dart
│   │   ├── review_model.dart
│   │   └── shop_model.dart
│   ├── repositories/                         # 8개 도메인 API Repository
│   │   ├── auth_repository.dart
│   │   ├── cart_order_repository.dart
│   │   ├── category_repository.dart
│   │   ├── community_repository.dart
│   │   ├── home_repository.dart
│   │   ├── likes_notification_repository.dart
│   │   ├── product_repository.dart
│   │   └── search_repository.dart
│   └── features/                             # 화면 및 Feature Provider
│       ├── auth/                             # auth_provider, login_screen, register_screen
│       ├── cart/                             # cart_provider, cart_screen
│       ├── category/                         # category_screen
│       ├── community/                        # community_list/detail/add_screen
│       ├── home/                             # home_screen
│       ├── mypage/                           # mypage, order_list, coupon, likes, review, notification, user_info, seller_apply
│       ├── order/                            # order_checkout_screen
│       ├── product/                          # product_detail_screen, product_list_screen
│       ├── search/                           # search_screen
│       └── shop/                             # shop_detail_screen
├── test/
│   └── widget_test.dart                      # 포맷터, 방어적 파싱, 앱 쉘 위젯 테스트
└── pubspec.yaml
```

---

## 시스템 아키텍쳐

### 1. 시스템 아키텍처 구성도

```mermaid
%%{init: {'theme': 'base', 'themeVariables': { 'background': '#ffffff', 'primaryColor': '#ffffff', 'primaryTextColor': '#000000', 'primaryBorderColor': '#222222', 'lineColor': '#222222', 'secondaryColor': '#ffffff', 'secondaryTextColor': '#000000', 'tertiaryColor': '#ffffff', 'tertiaryTextColor': '#000000', 'clusterBkg': '#ffffff', 'clusterBorder': '#222222', 'edgeLabelBackground': '#ffffff' }}}%%
flowchart TB
    subgraph Client["Flutter Mobile App - luckydoki_mobile"]
        UI["UI Layer - Material 3 Screens & Widgets"]
        Router["GoRouter - 5-Tab Shell & Detail Routes"]
        State["State Layer - Riverpod Providers"]
        Repo["Repository Layer - 8 Domain Repositories"]
        Net["Network & Storage - Dio + TokenStorage + SharedPreferences"]
        Img["Image Cache - LuckyImage + CachedNetworkImage"]

        UI --> Router
        UI --> State
        State --> Repo
        Repo --> Net
        UI --> Img
    end

    subgraph Backend["Spring Boot API - luckydoki-api :8080"]
        Sec["Security Filter & Mobile JWT - Access / Refresh-Token"]
        Ctrl["REST Controllers - Member, Product, Order, Cart, Community"]
        ImgCtrl["Image Proxy - /api/image/view2"]
    end

    subgraph Infra["Docker Compose Infrastructure"]
        MySQL["MySQL - Core Entities"]
        Redis["Redis - Refresh Token & Cache"]
        ES["Elasticsearch - Product & Community Search"]
        MinIO["MinIO - Object Storage"]
        Mongo["MongoDB & Kafka - Notifications & Events"]
    end

    Net -->|"HTTP REST + Bearer JWT"| Sec
    Sec --> Ctrl
    Img -->|"HTTP GET Image Stream"| ImgCtrl
    Ctrl --> MySQL
    Ctrl --> Redis
    Ctrl --> ES
    Ctrl --> Mongo
    ImgCtrl --> MinIO

    classDef whiteBox fill:#ffffff,stroke:#222222,stroke-width:1.5px,color:#000000
    class UI,Router,State,Repo,Net,Img,Sec,Ctrl,ImgCtrl,MySQL,Redis,ES,MinIO,Mongo whiteBox
```

### 2. ERD (Entity Relationship Diagram)

```mermaid
%%{init: {'theme': 'base', 'themeVariables': { 'background': '#ffffff', 'primaryColor': '#ffffff', 'primaryTextColor': '#000000', 'primaryBorderColor': '#222222', 'lineColor': '#222222', 'secondaryColor': '#ffffff', 'secondaryTextColor': '#000000', 'attributeBackgroundColorOdd': '#ffffff', 'attributeBackgroundColorEven': '#f5f5f5' }}}%%
erDiagram
    MEMBER {
        string email PK
        string nickName
        string phone
        string roleName
        string profileImage
        boolean sellerRequested
    }
    SHOP {
        long id PK
        string email FK
        string nickName
        string image
        string introduction
    }
    CATEGORY {
        long categoryId PK
        long parentId FK
        string name
        string logo
    }
    PRODUCT {
        long id PK
        string code
        long categoryId FK
        long shopId FK
        string name
        int price
        int discountPrice
        int discountRate
        int stockNumber
        string isNew
        string best
        string event
    }
    TAG {
        long id PK
        string name
    }
    CART_ITEM {
        long cartItemId PK
        string email FK
        long productId FK
        int qty
    }
    COUPON {
        long id PK
        string code
        string name
        int discountPrice
        int minimumUsageAmount
        string status
    }
    ORDERS {
        long orderId PK
        string orderCode
        string email FK
        long couponId FK
        int totalPrice
        int totalDiscountPrice
        string orderStatus
        string paymentStatus
    }
    ORDER_ITEM {
        long id PK
        long orderId FK
        long productId FK
        int count
        int orderPrice
        int discountPrice
    }
    REVIEW {
        long id PK
        string email FK
        long productId FK
        double rating
        string content
        string imageName
    }
    COMMUNITY {
        long id PK
        long shopId FK
        string nickName
        string title
        string content
        string createdAt
    }
    COMMENT {
        long id PK
        long communityId FK
        string nickName
        string content
    }
    LIKES {
        long id PK
        string email FK
        long productId FK
        long shopId FK
    }
    EVENT {
        long id PK
        string title
        string image
        string startAt
        string endAt
    }
    NOTIFICATION {
        string targetEmail FK
        string type
        string title
        string body
        string timestamp
    }

    MEMBER ||--o| SHOP : "upgrades to"
    MEMBER ||--o{ CART_ITEM : "owns"
    MEMBER ||--o{ ORDERS : "places"
    MEMBER ||--o{ REVIEW : "writes"
    MEMBER ||--o{ LIKES : "toggles"
    MEMBER ||--o{ NOTIFICATION : "receives"
    SHOP ||--o{ PRODUCT : "sells"
    SHOP ||--o{ COMMUNITY : "posts"
    CATEGORY ||--o{ CATEGORY : "subcategories"
    CATEGORY ||--o{ PRODUCT : "classifies"
    PRODUCT ||--o{ TAG : "tagged by"
    PRODUCT ||--o{ CART_ITEM : "added to"
    PRODUCT ||--o{ ORDER_ITEM : "ordered as"
    PRODUCT ||--o{ REVIEW : "reviewed in"
    COUPON ||--o{ ORDERS : "discounts"
    ORDERS ||--|{ ORDER_ITEM : "contains"
    COMMUNITY ||--o{ COMMENT : "has"
    COMMUNITY ||--o{ PRODUCT : "references"
```

### 3. 유즈케이스 다이어그램

```mermaid
%%{init: {'theme': 'base', 'themeVariables': { 'background': '#ffffff', 'primaryColor': '#ffffff', 'primaryTextColor': '#000000', 'primaryBorderColor': '#222222', 'lineColor': '#222222', 'clusterBkg': '#ffffff', 'clusterBorder': '#222222' }}}%%
flowchart LR
    Guest(["비회원 Guest"])
    Member(["일반 회원 Member"])
    Seller(["작가 Seller"])

    subgraph System["LuckyDoki Mobile App"]
        subgraph Browse["탐색 및 검색"]
            UC1(["홈 배너 및 추천/신작/할인 조회"])
            UC2(["3단계 카테고리 필터 및 정렬"])
            UC3(["작품/커뮤니티 통합 검색"])
            UC4(["작품 상세 및 작가 샵 조회"])
        end

        subgraph Auth["회원 및 프로필"]
            UC5(["이메일 로그인 / 회원가입"])
            UC6(["프로필 수정 / 다크 모드 설정"])
            UC7(["작가 입점 신청"])
        end

        subgraph Commerce["장바구니 및 주문"]
            UC8(["작품 및 샵 찜하기"])
            UC9(["장바구니 담기 / 수량 변경 / 삭제"])
            UC10(["쿠폰 등록 및 할인 적용 주문"])
            UC11(["주문내역 조회 및 주문 취소"])
            UC12(["상품 사진 리뷰 작성"])
        end

        subgraph CommunityUC["커뮤니티 및 알림"]
            UC13(["커뮤니티 피드 및 상세 조회"])
            UC14(["게시글 작성 - 이미지 및 작품 태그"])
            UC15(["댓글 작성 및 삭제"])
            UC16(["알림함 조회"])
        end
    end

    Guest --> UC1
    Guest --> UC2
    Guest --> UC3
    Guest --> UC4
    Guest --> UC5
    Guest --> UC13

    Member --> UC1
    Member --> UC2
    Member --> UC3
    Member --> UC4
    Member --> UC6
    Member --> UC7
    Member --> UC8
    Member --> UC9
    Member --> UC10
    Member --> UC11
    Member --> UC12
    Member --> UC13
    Member --> UC14
    Member --> UC15
    Member --> UC16

    Seller --> UC1
    Seller --> UC4
    Seller --> UC6
    Seller --> UC14
    Seller --> UC15

    classDef whiteNode fill:#ffffff,stroke:#222222,stroke-width:1.5px,color:#000000
    class Guest,Member,Seller,UC1,UC2,UC3,UC4,UC5,UC6,UC7,UC8,UC9,UC10,UC11,UC12,UC13,UC14,UC15,UC16 whiteNode
```

---

## 🔍 플로우 설명

### 4. 플로우 차트 (앱 탐색 및 구매 여정)

```mermaid
%%{init: {'theme': 'base', 'themeVariables': { 'background': '#ffffff', 'primaryColor': '#ffffff', 'primaryTextColor': '#000000', 'primaryBorderColor': '#222222', 'lineColor': '#222222', 'edgeLabelBackground': '#ffffff' }}}%%
flowchart TD
    Start(["앱 실행 - LuckyDokiApp"]) --> CheckToken{"SecureStorage에\nAccessToken 존재?"}
    CheckToken -->|"예"| LoadMe["GET /api/member/me\n세션 복원 & 장바구니/찜 동기화"]
    CheckToken -->|"아니오"| GuestMode["게스트 상태로 진입"]
    LoadMe --> Home["홈 화면\n배너 / AI 추천 / BEST / NEW / 특가"]
    GuestMode --> Home

    Home --> NavChoice{"사용자 탐색 경로"}
    NavChoice -->|"카테고리 탭"| Cat["대/중/소 분류 필터 & 정렬"]
    NavChoice -->|"검색 탭"| Search["인기/최근 검색어 & 통합 검색"]
    NavChoice -->|"커뮤니티 탭"| Comm["피드 조회 / 상세 / 댓글 / 글쓰기"]
    NavChoice -->|"마이 탭"| MyPage["프로필 / 쿠폰 / 찜 / 알림 / 다크모드"]

    Cat --> Detail["작품 상세 화면\n갤러리 / 샵 카드 / 리뷰 / 태그"]
    Search --> Detail
    Home -->|"상품 카드 탭"| Detail
    Comm -->|"태그 작품 탭"| Detail

    Detail --> AuthCheck{"로그인 상태?"}
    AuthCheck -->|"아니오 - 장바구니/구매/찜 탭"| Login["로그인 화면\nPOST /api/member/login"]
    Login --> Detail
    AuthCheck -->|"예"| ActionChoice{"구매 액션 선택"}

    ActionChoice -->|"장바구니 담기"| AddCart["POST /api/cart/item\n장바구니 배지 갱신"]
    AddCart --> CartScreen["장바구니 화면\n선택 / 수량 변경 / 삭제"]
    CartScreen --> Checkout["주문서 화면\n보유 쿠폰 선택 및 할인 계산"]
    ActionChoice -->|"바로 구매"| Checkout

    Checkout --> SubmitOrder["POST /api/order\n주문 생성 완료"]
    SubmitOrder --> Orders["주문내역 화면\n주문 취소 또는 사진 리뷰 작성"]

    classDef whiteFlow fill:#ffffff,stroke:#222222,stroke-width:1.5px,color:#000000
    class Start,CheckToken,LoadMe,GuestMode,Home,NavChoice,Cat,Search,Comm,MyPage,Detail,AuthCheck,Login,ActionChoice,AddCart,CartScreen,Checkout,SubmitOrder,Orders whiteFlow
```

### 5. 시퀀스 다이어그램 (모바일 JWT 자동 갱신 & 쿠폰 적용 주문)

```mermaid
%%{init: {'theme': 'base', 'themeVariables': { 'background': '#ffffff', 'primaryColor': '#ffffff', 'primaryTextColor': '#000000', 'primaryBorderColor': '#222222', 'lineColor': '#222222', 'actorBkg': '#ffffff', 'actorBorder': '#222222', 'actorTextColor': '#000000', 'signalColor': '#000000', 'signalTextColor': '#000000', 'noteBkgColor': '#ffffff', 'noteTextColor': '#000000', 'noteBorderColor': '#222222', 'activationBkgColor': '#ffffff', 'activationBorderColor': '#222222' }}}%%
sequenceDiagram
    actor User as 사용자
    participant App as Flutter UI / Riverpod
    participant Dio as Dio Interceptor
    participant Store as FlutterSecureStorage
    participant API as luckydoki-api (:8080)

    User->>App: 이메일/비밀번호 입력 후 로그인 클릭
    App->>API: POST /api/member/login?clientType=mobile
    API-->>App: 200 OK (accessToken, refreshToken, roles)
    App->>Store: accessToken, refreshToken 암호화 저장
    App->>API: GET /api/member/me (Bearer accessToken)
    API-->>App: 200 OK (MemberProfile + activeCouponCount)

    Note over User,API: 일정 시간 경과 후 AccessToken 만료 상태에서 주문 요청
    User->>App: 주문서에서 쿠폰 선택 후 주문 완료 클릭
    App->>Dio: POST /api/order (couponId, cartItems)
    Dio->>Store: readAccessToken()
    Dio->>API: POST /api/order (만료된 Bearer accessToken)
    API-->>Dio: 401 / ERROR_ACCESS_TOKEN

    Dio->>Store: readRefreshToken()
    Dio->>API: GET /api/member/refresh?clientType=mobile (Refresh-Token 헤더)
    alt Refresh Token 유효
        API-->>Dio: 200 OK (새 accessToken, refreshToken)
        Dio->>Store: 새 토큰 갱신 저장
        Dio->>API: POST /api/order 재요청 (새 Bearer accessToken)
        API-->>App: 200 OK 주문 생성 완료
        App-->>User: 장바구니 갱신 및 주문내역 화면 이동
    else Refresh Token 만료
        API-->>Dio: 401 Unauthorized
        Dio->>Store: clearAll()
        Dio-->>App: sessionExpiredSignalProvider 증가
        App-->>User: 로그아웃 처리 및 재로그인 안내
    end
```

### 주요 동작 요약
1. **앱 초기화 & 자동 로그인**: 앱 실행 시 `AuthNotifier`가 `TokenStorage`에서 `accessToken`을 확인해 유효한 경우 `/api/member/me`를 호출하여 프로필·장바구니 개수·찜 목록·알림을 자동 복원합니다.
2. **투명한 토큰 재발급 (`Dio` 인터셉터)**: `ERROR_ACCESS_TOKEN` 또는 `401` 응답이 발생하면 별도 `refreshDio` 인스턴스로 `/api/member/refresh?clientType=mobile` (`Refresh-Token` 헤더)을 호출해 동시 요청도 하나의 `Completer`로 안전하게 직렬화한 뒤 원래 API 요청을 재시도합니다.
3. **한글 파일명 및 멀티 플랫폼 URL 대응**: `AppEnv`가 Android 에뮬레이터에서는 `10.0.2.2:8080`으로 자동 연결하며, MinIO 이미지 경로(`/api/image/view2/{fileName}`)는 `Uri.encodeComponent`로 인코딩해 한글 파일명도 오류 없이 캐싱 렌더링합니다.
4. **이종 DTO 방어 파싱**: Elasticsearch 검색 결과(`id` 문자열, `tags` 공백 문자열)와 커뮤니티 중첩 상품(`uploadFileNames` 공백 구분 문자열)을 `formatters.dart`의 `parseInt`, `parseStringList`로 단일 `ProductModel`로 일관되게 정규화합니다.
