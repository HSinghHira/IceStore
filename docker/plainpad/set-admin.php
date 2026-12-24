<?php
// Puts this install's admin password on Plainpad's seeded admin account,
// only while that account still has upstream's shared default password.
// Prints "changed", "custom" (already changed) or "none" (no such user).
chdir('/var/www/html');
require 'vendor/autoload.php';
$app = require 'bootstrap/app.php';
$app->make(Illuminate\Contracts\Console\Kernel::class)->bootstrap();
$user = App\Models\User::where('email', 'admin@example.org')->first();
if (!$user) { echo "none\n"; exit(0); }
if (Illuminate\Support\Facades\Hash::check('12345678', $user->password)) {
    $user->password = Illuminate\Support\Facades\Hash::make(getenv('ICESTORE_ADMIN_PASSWORD'));
    $user->save();
    echo "changed\n";
} else {
    echo "custom\n";
}
