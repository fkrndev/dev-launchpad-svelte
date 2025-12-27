# Laravel + Inertia.js + Svelte + Sanctum Starter

Project Laravel dengan Inertia.js, Svelte 5, dan Laravel Sanctum untuk authentication session-based.

## 🚀 Features

- ✅ Laravel 12
- ✅ Inertia.js 2.0
- ✅ Svelte 5 (JavaScript, bukan TypeScript)
- ✅ Laravel Sanctum (Session-based authentication)
- ✅ Tailwind CSS 4.0
- ✅ Full authentication flow:
  - Sign In
  - Sign Up
  - Forgot Password
  - Reset Password
  - Logout

## 📋 Prerequisites

- PHP 8.2 atau lebih tinggi
- Composer
- Node.js & NPM
- SQLite (atau database lain sesuai preferensi)

## 🛠️ Installation

1. **Clone repository**
   ```bash
   cd laravel-base
   ```

2. **Install dependencies**
   ```bash
   composer install
   npm install
   ```

3. **Setup environment**
   ```bash
   cp .env.example .env
   php artisan key:generate
   ```

4. **Create database**
   ```bash
   # Untuk SQLite (default)
   touch database/database.sqlite
   
   # Atau update .env untuk database lain
   ```

5. **Run migrations dan seeder**
   ```bash
   php artisan migrate:fresh --seed
   ```

6. **Start development server**
   ```bash
   # Terminal 1: Laravel server
   php artisan serve
   
   # Terminal 2: Vite dev server
   npm run dev
   ```

   Atau gunakan concurrently (sudah terinstall):
   ```bash
   composer dev
   ```

## 👤 Default User

Setelah menjalankan seeder, Anda bisa login dengan:

- **Email**: test@example.com
- **Password**: password

## 📁 Project Structure

```
resources/
├── js/
│   ├── app.js                 # Entry point
│   ├── bootstrap.js           # Axios & Sanctum config
│   ├── components/            # Reusable components
│   ├── layouts/               # Layout components
│   └── pages/
│       ├── auth/
│       │   ├── SignIn.svelte
│       │   ├── SignUp.svelte
│       │   ├── ForgotPassword.svelte
│       │   └── ResetPassword.svelte
│       └── Home.svelte        # Home page
└── views/
    └── app.blade.php          # Root template
```

## 🔐 Authentication Flow

### Session-based Authentication

Project ini menggunakan Laravel Sanctum dengan session-based authentication (bukan token-based). Ini cocok untuk SPA yang di-host di domain yang sama dengan API.

### CSRF Protection

CSRF protection sudah dikonfigurasi di `bootstrap.js`:

```javascript
window.axios.defaults.withCredentials = true;
window.axios.defaults.withXSRFToken = true;
```

### Routes

- `GET /login` - Halaman login
- `POST /login` - Process login
- `GET /register` - Halaman register
- `POST /register` - Process registration
- `GET /forgot-password` - Halaman forgot password
- `POST /forgot-password` - Send reset link
- `GET /reset-password/{token}` - Halaman reset password
- `POST /reset-password` - Process password reset
- `POST /logout` - Logout
- `GET /` - Home (protected)

## 🎨 Customization

### Mengubah warna tema

Setiap halaman auth menggunakan gradient yang berbeda:
- **Sign In**: Blue to Indigo
- **Sign Up**: Purple to Pink
- **Forgot Password**: Green to Teal
- **Reset Password**: Orange to Amber
- **Home**: Indigo to Purple to Pink

Anda bisa mengubah warna di file Svelte masing-masing.

### Menambahkan halaman baru

1. Buat file Svelte di `resources/js/pages/`
2. Tambahkan route di `routes/web.php`
3. Buat controller jika diperlukan

## 📧 Email Configuration

Untuk forgot password & reset password, Anda perlu mengkonfigurasi email di `.env`:

```env
MAIL_MAILER=smtp
MAIL_HOST=smtp.mailtrap.io
MAIL_PORT=2525
MAIL_USERNAME=your_username
MAIL_PASSWORD=your_password
MAIL_FROM_ADDRESS="noreply@example.com"
MAIL_FROM_NAME="${APP_NAME}"
```

Untuk development, Anda bisa menggunakan:
- Mailtrap
- MailHog
- Log driver (default)

## 🚀 Production Build

```bash
npm run build
```

## 📝 Notes

- Project ini **TIDAK menggunakan TypeScript**, semua file menggunakan JavaScript murni
- Menggunakan Svelte 5 dengan runes syntax (`$props`, `$state`, dll)
- Session driver menggunakan database (bukan file)
- CSRF protection aktif untuk semua POST requests

## 🤝 Contributing

Feel free to submit issues or pull requests!

## 📄 License

MIT License
