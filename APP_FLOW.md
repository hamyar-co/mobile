# Hamyar Mobile App — Complete Flow

## 1. Application Entry & Navigation Flow

```mermaid
graph TD
    START([App Launch]) --> SPLASH_NODE[Splash Page]

    subgraph SPLASH_SCREEN[Splash Screen - Animated 2.5s]
        SPLASH_NODE --> |Animation plays| AUTH_CHECK{Check Auth}
    end

    AUTH_CHECK -->|Has stored token| HOME_NODE[Home Page]
    AUTH_CHECK -->|No token| DEMO_CHECK{isDemo?}

    DEMO_CHECK -->|true| ONBOARDING_OR_LANDING{onboarding_seen?}
    DEMO_CHECK -->|false| NETWORK_CHECK["Check Backend Connection<br>GET /api/v1/landing<br>5s timeout"]

    NETWORK_CHECK -->|Connected| ONBOARDING_OR_LANDING
    NETWORK_CHECK -->|Failed| CONN_ERROR[Connection Error Overlay]

    CONN_ERROR -->|"User taps تلاش مجدد"| NETWORK_CHECK

    ONBOARDING_OR_LANDING -->|false - First launch| ONBOARDING_PAGE[Onboarding Page]
    ONBOARDING_OR_LANDING -->|true - Returning| LANDING_PAGE[Landing Page]

    subgraph ONBOARDING[Onboarding - 3 Slides]
        direction LR
        S1[Slide 1: Services] --> S2[Slide 2: Ambassadors]
        S2 --> S3[Slide 3: Secure Payment]
        S3 --> SAVE_ONBOARDED[Save onboarding_seen=true]
    end

    ONBOARDING_PAGE --> ONBOARDING
    SAVE_ONBOARDED --> LANDING_PAGE

    LANDING_PAGE --> |"ثبت درخواست / شروع"| LOGIN_PAGE[Login Page]

    subgraph LOGIN[Login with Phone]
        direction TB
        ENTER_PHONE["Enter Phone Number<br>11 digits starting with 09"]
        ENTER_PHONE --> SEND_OTP{isDemo?}
        SEND_OTP -->|true| SIMULATE[Simulate 1s delay]
        SEND_OTP -->|false| API_SEND_OTP[POST /api/v1/auth/send-otp]
        API_SEND_OTP -->|10s timeout| CHECK_SUCCESS{Success?}
        API_SEND_OTP -->|HTTP error| SHOW_ERROR[Show error message]
        SIMULATE --> OTP_PAGE_NODE
        API_SEND_OTP -->|Success| OTP_PAGE_NODE[OTP Page]
        CHECK_SUCCESS -->|No| SHOW_ERROR
        CHECK_SUCCESS -->|Yes| OTP_PAGE_NODE
        SHOW_ERROR --> ENTER_PHONE
    end

    LOGIN_PAGE --> LOGIN

    subgraph OTP[OTP Verification]
        ENTER_OTP[Enter 6-digit code]
        ENTER_OTP --> VERIFY{isDemo?}
        VERIFY -->|true| SIMULATE_VERIFY[Simulate 1s delay]
        VERIFY -->|false| API_VERIFY[POST /api/v1/auth/verify-otp]
        API_VERIFY -->|Success| SAVE_TOKENS
        API_VERIFY -->|Error| SHOW_OTP_ERROR[Show error]
        SIMULATE_VERIFY --> MOCK_DATA[Return mock JWT + user]
        MOCK_DATA --> SAVE_TOKENS[Save tokens to SecureStorage]
        SAVE_TOKENS --> NAV_HOME
        SHOW_OTP_ERROR --> ENTER_OTP
    end

    OTP_PAGE_NODE --> OTP
    NAV_HOME[Navigate to /home] --> HOME_NODE

    style START fill:#1B5E38,color:#fff
    style HOME_NODE fill:#1B5E38,color:#fff
    style CONN_ERROR fill:#E53935,color:#fff
    style SHOW_ERROR fill:#E53935,color:#fff
    style SHOW_OTP_ERROR fill:#E53935,color:#fff

    classDef public fill:#E8F5EE,stroke:#1B5E38
    classDef auth fill:#E8F5EE,stroke:#1B5E38
    class SPLASH_NODE,LANDING_PAGE,ONBOARDING_PAGE public
    class LOGIN_PAGE,OTP_PAGE_NODE auth
```

---

## 2. Main App — Home & Bottom Navigation

```mermaid
graph TD
    HOME_NODE[Home Page] --> BOTTOM_NAV{User Role}
    
    BOTTOM_NAV -->|Customer<br>5 tabs| CUSTOMER_NAV[Customer Navigation Bar]
    BOTTOM_NAV -->|Ambassador<br>4 tabs| AMBASSADOR_NAV[Ambassador Navigation Bar]
    
    subgraph CUSTOMER[Customer - 5 Tabs]
        C0[Tab 0: خانه<br>Home Feed] --> HOME_FEED
        C1[Tab 1: درخواست‌ها<br>My Requests] --> REQUESTS_LIST
        C2[Tab 2: پیام‌ها<br>Messages] --> CHAT_LIST
        C3[Tab 3: کیف‌پول<br>Wallet] --> WALLET_PAGE
        C4[Tab 4: پروفایل<br>Profile] --> PROFILE_PAGE
    end
    
    subgraph AMBASSADOR[Ambassador - 4 Tabs]
        A0[Tab 0: خانه<br>Home Feed] --> HOME_FEED
        A1[Tab 1: سفارش‌ها<br>Orders] --> AMBASSADOR_REQUESTS
        A2[Tab 2: پیام‌ها<br>Messages] --> CHAT_LIST
        A3[Tab 3: حساب من<br>My Account] --> PROFILE_PAGE
    end
    
    CUSTOMER_NAV --> CUSTOMER
    AMBASSADOR_NAV --> AMBASSADOR
    
    subgraph HOME_FEED[Home Feed]
        direction TB
        GREETING[Greeting Banner with gradient]
        SERVICE_CATEGORIES[Service Categories Grid<br>6 items: خرید/اداری/حمل/تعمیرات/منزل/سایر]
        RECENT_REQUESTS[Recent Requests Section]
        GREETING --> SERVICE_CATEGORIES
        SERVICE_CATEGORIES --> RECENT_REQUESTS
    end
    
    style HOME_NODE fill:#1B5E38,color:#fff
    style HOME_FEED fill:#E8F5EE,stroke:#1B5E38
    style CUSTOMER_NAV fill:#1B5E38,color:#fff
    style AMBASSADOR_NAV fill:#1B5E38,color:#fff
```

---

## 3. Requests Flow (Customer)

```mermaid
graph TD
    REQUESTS_LIST[My Requests Page<br>/requests] --> TAB_BAR{Tab}
    
    TAB_BAR --> TAB_IN_PROGRESS[Tab: در حال انجام]
    TAB_BAR --> TAB_COMPLETED[Tab: تکمیل شده]
    
    TAB_IN_PROGRESS --> REQUEST_CARD[Request Card<br>service type, status, address, price]
    TAB_COMPLETED --> REQUEST_CARD
    
    REQUEST_CARD -->|Tap card| REQUEST_DETAIL[Request Detail<br>/requests/:id]
    
    subgraph REQUEST_CREATE[Create Request Flow]
        CREATE_BTN["+ ثبت درخواست<br>from home banner or tab"]
        CREATE_BTN --> CREATE_FORM[Create Request Page<br>/requests/create]
        CREATE_FORM --> SERVICE_TYPE[Select Service Type<br>6 options selector]
        CREATE_FORM --> DESCRIPTION[Enter Description<br>up to 1000 chars]
        CREATE_FORM --> ORIGIN[Select Origin Location<br>opens Map Picker]
        CREATE_FORM --> DESTINATION[Select Destination<br>opens Map Picker - optional]
        CREATE_FORM --> TIME_SLOT[Select Time<br>فوری / امروز / زمان‌دار]
        CREATE_FORM --> BUDGET[Enter Budget - optional]
        CREATE_FORM --> IMAGES[Attach Images<br>up to 5 photos]
        CREATE_FORM --> TRUST_BADGES[Trust & Security Badges]
        CREATE_FORM --> SUBMIT_BTN["دیدن همیاران نزدیک<br>Submit Button"]
    end
    
    REQUESTS_LIST -->|"FAB or Banner"| CREATE_BTN
    
    subgraph MAP_PICKER[Map Picker<br>/requests/map-picker]
        MAP[Flutter Map<br>OpenStreetMap]
        CONFIRM[تأیید موقعیت Button]
        MAP --> CONFIRM
        CONFIRM -->|returns address string| CREATE_FORM
    end
    
    CREATE_FORM --> ORIGIN --> MAP_PICKER
    CREATE_FORM --> DESTINATION --> MAP_PICKER
    
    style REQUESTS_LIST fill:#E8F5EE,stroke:#1B5E38
    style REQUEST_DETAIL fill:#E8F5EE,stroke:#1B5E38
    style MAP_PICKER fill:#E8F5EE,stroke:#1B5E38
```

### 3a. Request Detail — Customer View

```mermaid
graph TD
    REQUEST_DETAIL[Request Detail Page<br>/requests/:id] --> CUSTOMER_OR_SAFIR{User Role}
    
    CUSTOMER_OR_SAFIR -->|Customer| CUSTOMER_VIEW[Customer View]
    CUSTOMER_OR_SAFIR -->|Ambassador| AMBASSADOR_VIEW[Ambassador View]
    
    subgraph CUSTOMER_VIEW[Customer View]
        STATUS[Status Chip: در حال انجام]
        ASSIGNED_SAFIR[Assigned Safir Card<br>name, rating, avatar]
        SAFIR_ACTIONS[Safir Action Buttons<br>مشاهده پروفایل / چت / تماس]
        ETA[Estimated Time of Arrival]
        LIVE_MAP[Live Map with Route<br>FlutterMap + Polyline]
        STEP_PROGRESS[Order Progress Timeline<br>5 steps: ثبت ← تأیید ← مسیر ← انجام ← تحویل]
        ORDER_DETAILS[Order Details Card<br>type, origin, destination, description, price]
        BOTTOM_ACTIONS[Bottom Action Bar<br>لغو درخواست / اشتراک‌گذاری / تماس]
    end
    
    subgraph AMBASSADOR_VIEW[Ambassador View]
        CUSTOMER_INFO[Customer Info Card<br>name, avatar]
        CUSTOMER_ACTION[Call Customer Button]
        AMBASSADOR_BOTTOM[Bottom Action Bar<br>شروع کار / مشکل در سفارش]
    end
    
    CUSTOMER_VIEW -->|Tap Chat| CHAT_PAGE[Chat Page<br>/chat/:id]
    CUSTOMER_VIEW -->|Tap Profile| OTHER_USER_PROFILE[User Profile]
    AMBASSADOR_VIEW -->|Tap Call| PHONE_CALL[Phone Dialer]
```

---

## 4. Bidding Flow

```mermaid
graph TD
    subgraph BIDDING[Bidding Process]
        REQUEST_CREATED[Request Created] --> NEARBY_SAFIRS[Find Nearby Safirs<br>/bids/:requestId]
        NEARBY_SAFIRS --> BID_LIST[Ambassador Bids List]
        
        subgraph AMBASSADOR_BIDDING[Ambassador Side]
            AMB_NOTIFICATION[New Request Notification<br>socket: request:status]
            AMB_NOTIFICATION --> CREATE_BID_FORM[Create Bid Form<br>price + message + ETA]
            CREATE_BID_FORM --> SUBMIT_BID[Submit Bid<br>POST /api/v1/bids]
        end
        
        BID_LIST --> BID_CARD[Bid Card<br>name, rating, jobs count, distance, price]
        BID_CARD -->|Customer taps<br>انتخاب| ACCEPT_BID[Accept Bid<br>POST /api/v1/bids/:id/accept]
        ACCEPT_BID --> REQUEST_IN_PROGRESS[Request → در حال انجام]
        BID_CARD -->|Customer taps<br>رد| REJECT_BID[Reject Bid<br>POST /api/v1/bids/:id/reject]
        
        REQUEST_IN_PROGRESS --> ASSIGNED_SAFIR[Safir Assigned]
        ASSIGNED_SAFIR -->|Real-time updates| LIVE_TRACKING[Live Tracking<br>socket + map]
    end
    
    subgraph SAFIR_LIST_ITEM[Safir List Item]
        AVATAR[Safir Avatar<br>online indicator]
        INFO[Name + Rating + Distance]
        PRICE[Price in Toman]
        SELECT_BTN[انتخاب Button<br>variant: outline]
    end
    
    BID_LIST --> SAFIR_LIST_ITEM
    
    style BIDDING fill:#E8F5EE,stroke:#1B5E38
    style AMBASSADOR_BIDDING fill:#E8F5EE,stroke:#1B5E38
```

---

## 5. Chat & Messaging Flow

```mermaid
graph TD
    CHAT_LIST[Chat List Page<br>/chat] --> CHATS{Messages?}
    
    CHATS -->|No chats| EMPTY_CHATS[Empty State<br>Icon + "پیامی وجود ندارد"]
    CHATS -->|Has chats| CHAT_THREADS[List of Chat Threads]
    
    subgraph CHAT_THREAD[Chat Thread]
        THREAD_ITEM[ListTile<br>Avatar + Name + Last Message + Time + Unread Badge]
        THREAD_ITEM -->|Tap| CHAT_DETAIL[Chat Page<br>/chat/:id]
    end
    
    subgraph CHAT_DETAIL_VIEW[Chat Page]
        APP_BAR[AppBar<br>Name + Online Status + Avatar]
        MESSAGE_LIST[Message List<br>scrollable]
        INPUT_BAR[Bottom Input Bar]
    end
    
    subgraph MESSAGES[Messages]
        RECEIVED_MSG[Received Message Bubble<br>white bg, right-aligned]
        SENT_MSG[Sent Message Bubble<br>green bg, left-aligned]
        MAP_MSG[Location Message<br>FlutterMap preview]
    end
    
    subgraph INPUT_BAR_DETAIL[Input Bar]
        ATTACH_BTN[Attach Button]
        CAMERA_BTN[Camera Button]
        TEXT_FIELD[Text Field - RTL]
        SEND_BTN[Send Button<br>green circle]
    end
    
    CHAT_DETAIL --> MESSAGE_LIST
    MESSAGE_LIST --> RECEIVED_MSG
    MESSAGE_LIST --> SENT_MSG
    MESSAGE_LIST --> MAP_MSG
    CHAT_DETAIL --> INPUT_BAR
    INPUT_BAR --> INPUT_BAR_DETAIL
    
    CHAT_LIST --> CHAT_THREADS
    CHAT_THREADS --> CHAT_THREAD
    
    style CHAT_LIST fill:#E8F5EE,stroke:#1B5E38
    style CHAT_DETAIL fill:#E8F5EE,stroke:#1B5E38
```

---

## 6. Wallet & Payment Flow

```mermaid
graph TD
    WALLET_PAGE[Wallet Page<br>/wallet] --> WALLET_CONTENT
    
    subgraph WALLET_CONTENT[Wallet Content]
        BALANCE_CARD["Wallet Balance Card<br>green gradient<br>Balance: 2,500,000 تومان<br>Charge Button"]
        QUICK_ACTIONS[Quick Actions Row<br>کارت به کارت / انتقال / برداشت / تاریخچه]
        RECENT_TXNS[Recent Transactions List]
        VIEW_ALL[دیدن همه Link]
    end
    
    QUICK_ACTIONS -->|شارژ| CHARGE_SHEET[Charge Sheet<br>Modal Bottom Sheet]
    QUICK_ACTIONS -->|برداشت| WITHDRAW_SHEET[Withdraw Sheet<br>Modal Bottom Sheet]
    QUICK_ACTIONS -->|تاریخچه| TRANSACTIONS[All Transactions]
    
    subgraph CHARGE[Charge Wallet]
        CHARGE_SHEET --> AMOUNT_SELECT[Select Amount<br>100k / 200k / 500k / 1M / 2M / Other]
        AMOUNT_SELECT --> CUSTOM_AMOUNT[Custom Amount Input]
        AMOUNT_SELECT --> CONFIRM_CHARGE[Confirm & Pay Button]
    end
    
    subgraph WITHDRAW[Withdraw Money]
        WITHDRAW_SHEET --> AVAILABLE_BALANCE[Show Available Balance<br>2,500,000 تومان]
        AVAILABLE_BALANCE --> AMOUNT_INPUT[Enter Amount]
        AMOUNT_INPUT --> BANK_INFO[Bank Account Info Box]
        BANK_INFO --> REQUEST_WITHDRAW[درخواست برداشت Button]
    end
    
    BALANCE_CARD -->|Tap| CHARGE_PAGE[Charge Page<br>/wallet/charge]
    
    subgraph CHARGE_PAGE_FULL[Charge Page Full]
        AMOUNT_PRESETS[Amount Presets<br>100k / 200k / 500k / 1M / 2M]
        CUSTOM_INPUT[Custom Amount Field<br>مبلغ دلخواه + تومان suffix]
        PAY_BTN[Confirm & Pay Button]
    end
    
    subgraph PAYMENT[Payment Gateway]
        PAYMENT_PAGE[Payment Page<br>/payment]
        AMOUNT_DISPLAY[Amount Display Card<br>150,000 تومان]
        PAYMENT_METHOD[Payment Method<br>زرین‌پال / درگاه مستقیم]
        CONFIRM_PAY[Confirm & Pay Button]
    end
    
    subgraph TRANSACTION_ITEM[Transaction Tile]
        TXN_ICON[Icon by type]
        TXN_DESC[Description<br>e.g. شارژ کیف پول]
        TXN_DATE[Date & Time]
        TXN_AMOUNT[Amount<br>green=+, red=-]
    end
    
    RECENT_TXNS --> TRANSACTION_ITEM
    
    style WALLET_PAGE fill:#E8F5EE,stroke:#1B5E38
    style PAYMENT fill:#E8F5EE,stroke:#1B5E38
```

---

## 7. Profile & Settings Flow

```mermaid
graph TD
    PROFILE_PAGE[Profile Page<br>/profile] --> PROFILE_CONTENT
    
    subgraph PROFILE_CONTENT[Profile Content]
        HEADER["Header<br>Navy Gradient<br>Settings Icon + Avatar + Name + Level Badge"]
        STATS_ROW[Stats Card<br>تعداد سفارش / انجام شده / درحال انجام / امتیاز]
        MENU_SECTION[Mega Menu Section<br>White card with dividers]
        BADGE_SECTION[Level Badge Card]
    end
    
    subgraph MENU[Profile Menu Items]
        MI1[اطلاعات شخصی]
        MI2[آدرس‌های من]
        MI3[روش‌های پرداخت]
        MI4[کارت‌های بانکی]
        MI5[کیف پول → /wallet]
        MI6[دعوت از دوستان]
        MI7[سوالات متداول]
        MI8[تنظیمات → /profile/settings]
    end
    
    MENU_SECTION --> MENU
    MI5 --> WALLET_PAGE
    
    PROFILE_PAGE -->|Settings Icon| SETTINGS_PAGE[Settings Page<br>/profile/settings]
    
    subgraph SETTINGS[Settings Content]
        SETTINGS_CARD[White Card with Menu Items]
        LOGOUT_BTN[خروج از حساب Button<br>outlined danger style]
    end
    
    subgraph SETTINGS_MENU[Settings Menu]
        SM1[اعلان‌ها - Switch]
        SM2[حالت تاریک - Switch]
        SM3[زبان: فارسی]
        SM4[شرایط استفاده]
        SM5[حریم خصوصی]
        SM6[پشتیبانی]
        SM7[درباره: v1.0.0]
    end
    
    SETTINGS_CARD --> SETTINGS_MENU
    
    LOGOUT_BTN --> LOGOUT_DIALOG[Logout Confirm Dialog]
    LOGOUT_DIALOG -->|Confirm| CLEAR_TOKENS["Clear SecureStorage<br>→ Splash"]
    LOGOUT_DIALOG -->|Cancel| CLOSE_DIALOG
    
    style PROFILE_PAGE fill:#E8F5EE,stroke:#1B5E38
    style SETTINGS_PAGE fill:#E8F5EE,stroke:#1B5E38
```

---

## 8. Ambassador / Safir Specific Flow

```mermaid
graph TD
    AMBASSADOR_FLOW[Ambassador User] --> AMB_NAV
    
    subgraph AMB_NAV[Ambassador Navigation]
        AW0[Tab 0: Home]
        AW1[Tab 1: سفارش‌ها - Available Requests]
        AW2[Tab 2: Messages]
        AW3[Tab 3: حساب من - Account]
    end
    
    AW1 --> AVAILABLE_REQUESTS[Available Requests List<br>POST /api/v1/requests]
    
    subgraph AVAILABLE_REQUESTS_DETAIL[Available Requests]
        REQ_CARD[Request Card<br>type, location, budget, status: open]
        REQ_CARD -->|Tap| REQ_DETAIL_AMB[Request Detail<br>Ambassador View]
    end
    
    subgraph AMB_REQUEST_DETAIL[Ambassador Request View]
        CUSTOMER_INFO[Customer Info<br>name + avatar]
        JOB_DETAILS[Job Details<br>description, location, time]
        PLACE_BID_BTN[ثبت پیشنهاد Button<br>opens Bid Form]
    end
    
    subgraph BID_FORM[Bid Creation Form]
        PRICE_INPUT[Proposed Price]
        MESSAGE_INPUT[Bid Message]
        ETA_INPUT[Estimated Time]
        SUBMIT_BID_BTN[ارسال پیشنهاد Button]
    end
    
    PLACE_BID_BTN --> BID_FORM
    BID_FORM -->|Success| BID_SUBMITTED[Bid Submitted<br>Socket updates]
    
    subgraph AMB_JOURNEY[Journey After Bid Accepted]
        ACCEPTED_NOTIFICATION[Notification: bid:accepted]
        ACCEPTED_NOTIFICATION --> START_WORK[Start Work Button]
        START_WORK --> IN_PROGRESS[Request: در حال انجام]
        IN_PROGRESS --> COMPLETE[Complete Work]
        COMPLETE --> WAITING_PAYMENT[Waiting for Payment]
        WAITING_PAYMENT --> PAID[Payment Released]
        PAID --> RATING[Rating from Customer]
    end
    
    PROFILE_PAGE -->|Switch Role| SWITCH_ROLE{Switch to}
    SWITCH_ROLE -->|مشتری| SWITCH_TO_CUSTOMER[Switch to Customer<br>API: switch-role]
    SWITCH_ROLE -->|سفیر| SWITCH_TO_AMBASSADOR[Switch to Ambassador<br>API: switch-role]
    
    SWITCH_TO_CUSTOMER --> REFRESH_TOKEN_1[New JWT issued<br>refresh page]
    SWITCH_TO_AMBASSADOR --> REFRESH_TOKEN_2[New JWT issued<br>refresh page]
    
    style AMBASSADOR_FLOW fill:#E8F5EE,stroke:#1B5E38
    style AMB_JOURNEY fill:#E8F5EE,stroke:#1B5E38
```

---

## 9. Rating Flow

```mermaid
graph TD
    SUBSCRIBE_RATING{Rating Trigger}
    SUBSCRIBE_RATING -->|Order Completed| RATING_PAGE[Rating Page<br>/rating/:id]
    
    subgraph RATING_PAGE_CONTENT[Rating Page Content]
        HEADER_TEXT["How was your experience?"]
        SAFIR_AVATAR[Safir Avatar + Name]
        STAR_RATING[5 Star Rating<br>tap to select]
        COMMENT_FIELD[Comment TextField<br>optional]
        SUBMIT_RATING_BTN[ثبت امتیاز Button<br>disabled until star selected]
    end
    
    RATING_PAGE --> HEADER_TEXT
    RATING_PAGE --> SAFIR_AVATAR
    RATING_PAGE --> STAR_RATING
    RATING_PAGE --> COMMENT_FIELD
    RATING_PAGE --> SUBMIT_RATING_BTN
    
    SUBMIT_RATING_BTN -->|Submit| RATING_SUBMITTED[Rating Submitted<br>Socket: bid:new]
    
    style RATING_PAGE fill:#E8F5EE,stroke:#1B5E38
```

---

## 10. Real-time Events (Socket.IO)

```mermaid
graph LR
    SERVER[Backend Server] -->|Socket.IO| CLIENT[Flutter App]
    
    SERVER -->|"bid:new"| CLIENT
    SERVER -->|"request:status"| CLIENT
    SERVER -->|"chat:new_message"| CLIENT
    SERVER -->|"payment:escrow_held"| CLIENT
    
    CLIENT -->|"chat:send_message"| SERVER
    
    style SERVER fill:#1B5E38,color:#fff
    style CLIENT fill:#217A48,color:#fff
```

---

## 11. Complete Route Map

| Path | Page | Auth | Role | Description |
|------|------|:----:|:----:|------|
| `/splash` | SplashPage | No | - | Animated splash with network check |
| `/onboarding` | OnboardingPage | No | - | 3-slide onboarding (first launch) |
| `/` | LandingPage | No | - | Marketing landing page |
| `/landing` | LandingPage | No | - | Alias for after onboarding |
| `/login` | LoginPage | No | - | Phone number input |
| `/otp` | OtpPage | No | - | 6-digit OTP verification |
| `/home` | HomePage | Yes | Both | Main app with service categories |
| `/requests` | RequestListPage | Yes | Both | My requests/orders with tabs |
| `/requests/create` | CreateRequestPage | Yes | Customer | New request form |
| `/requests/map-picker` | MapPickerPage | Yes | Both | Map location picker |
| `/requests/:id` | RequestDetailPage | Yes | Both | Request detail (role-based view) |
| `/bids/:requestId` | BidDetailPage | Yes | Customer | Safir bids list |
| `/chat` | ChatListPage | Yes | Both | Chat conversations |
| `/chat/:id` | ChatPage | Yes | Both | Individual chat with map |
| `/wallet` | WalletPage | Yes | Customer | Balance + transactions |
| `/wallet/charge` | ChargeWalletPage | Yes | Customer | Top-up wallet |
| `/payment` | PaymentPage | Yes | Customer | Payment gateway |
| `/profile` | ProfilePage | Yes | Both | User profile + menu + role switch |
| `/profile/settings` | SettingsPage | Yes | Both | App settings + logout |
| `/rating/:id` | RatingPage | Yes | Customer | Rate completed order |

---

## 12. Architecture Overview

```mermaid
graph LR
    APP[Flutter App<br/>Port: mobile] --> GW["Gateway (NestJS)<br/>Port: 3000"]
    
    GW --> AUTH[Auth Service<br/>RabbitMQ: auth-service]
    GW --> SMS[SMS Service<br/>RabbitMQ: sms-service]
    GW --> REQ[Request Service<br/>RabbitMQ: request-service]
    GW --> CHAT[Chat Service<br/>RabbitMQ: chat-service]
    GW --> PAY[Payment Service<br/>RabbitMQ: payment-service]
    GW --> NOTIF[Notification Service<br/>RabbitMQ: notification-service]
    
    AUTH --> AUTH_DB[(PostgreSQL<br/>Users)]
    AUTH --> AUTH_REDIS[(Redis<br/>OTP, Sessions)]
    SMS --> SMS_REDIS[(Redis<br/>SMS Logs)]
    REQ --> REQ_DB[(PostgreSQL<br/>Requests, Bids)]
    CHAT --> CHAT_DB[(PostgreSQL<br/>Chats, Messages)]
    PAY --> PAY_DB[(PostgreSQL<br/>Wallets, Transactions)]
    
    subgraph INFRA[Infrastructure]
        PG[PostgreSQL :5432]
        RD[Redis :6379]
        RMQ[RabbitMQ :5672]
        ES[Elasticsearch :9200]
    end
    
    AUTH_DB --> PG
    REQ_DB --> PG
    CHAT_DB --> PG
    PAY_DB --> PG
    
    AUTH_REDIS --> RD
    SMS_REDIS --> RD
    
    AUTH --> RMQ
    SMS --> RMQ
    REQ --> RMQ
    CHAT --> RMQ
    PAY --> RMQ
    NOTIF --> RMQ
    GW --> RMQ
    
    style APP fill:#1B5E38,color:#fff
    style GW fill:#217A48,color:#fff
    style INFRA fill:#1B2B1E,color:#fff
```

---

## 13. Environment Configuration

### backend/.env

```env
# Database
DATABASE_URL=postgresql://hamyar:change_me_in_production@localhost:5432/hamyar

# Redis
REDIS_URL=redis://default:change_me_in_production@localhost:6379

# RabbitMQ
RABBITMQ_URL=amqp://hamyar:change_me_in_production@localhost:5672

# JWT
JWT_SECRET=change_me_in_production
JWT_REFRESH_SECRET=change_me_in_production_refresh

# Server
PORT=3000
ADMIN_PORT=3001
CORS_ORIGIN=*
NODE_ENV=development
```

### lib/core/config/app_config.dart

| Constant | Default | Description |
|----------|---------|-------------|
| `isDemo` | `true` | Mock mode without backend |
| `baseUrl` | `http://localhost:3000/api/v1` | Backend API URL |
| `mockOtpCode` | `123456` | Accepted in demo (any 6 digits) |
| `socketUrl` | `http://localhost:3000` | Socket.IO server |
| `requestTimeout` | `30s` | Dio HTTP timeout |

---

## 14. Auth State & Token Flow

```mermaid
stateDiagram-v2
    [*] --> Splash : App Launch
    
    Splash --> CheckAuth : Animation Complete
    
    CheckAuth --> Authenticated : Valid JWT in SecureStorage
    CheckAuth --> Unauthenticated : No Token / Expired
    
    Authenticated --> Home : Navigate to /home
    
    Unauthenticated --> Login : isDemo OR Network OK
    Unauthenticated --> ErrorOverlay : Network Failed
    
    Login --> PhoneEntered : Send OTP
    
    PhoneEntered --> OTPVerified : Verify OTP
    OTPVerified --> Authenticated : Save JWT tokens
    
    Authenticated --> LoggedOut : User taps Logout
    LoggedOut --> Splash : Clear Storage
    
    Authenticated --> SessionExpired : Token Expired
    SessionExpired --> Login : Redirect
    
    note right of Authenticated
        JWT Access: 15min
        Refresh: 30 days
        Stored in FlutterSecureStorage
    end note
```

---

## 15. Key Design Patterns

### Screen Structure
```
Screen
├── Scaffold
│   ├── AppBar (transparent bg, navy text)
│   ├── Body (white cards, borderRadius: 24)
│   │   └── Column → sections
│   └── BottomNavigationBar (if authenticated)
```

### Styling Tokens
- **Primary**: `#1B5E38` (dark green)
- **Navy/Dark**: `#1B2B1E` (forest)
- **Background**: `#F5F7F5` (light grey-green)
- **Cards**: White, `borderRadius: 24`, `boxShadow: cardShadow`
- **Buttons**: `borderRadius: 16`, `elevation: 0`
- **Font**: Vazirmatn, RTL layout
- **Inputs**: Filled surfaceVariant bg, no border until focused

### Navigation
- **GoRouter** with `refreshListenable` for auth-based redirects
- **Smooth transitions**: `CustomTransitionPage` with slide + fade
- **Public routes**: `/splash`, `/onboarding`, `/`, `/landing`, `/login`, `/otp`
- **Protected routes**: All others → redirect to `/login` if unauthenticated
- **Demo mode**: Skips auth check → full access without backend
