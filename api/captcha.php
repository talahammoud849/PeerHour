<?php
// Gives the app a new CAPTCHA picture for the login and registration screens.
require __DIR__ . '/includes/bootstrap.php';
require __DIR__ . '/includes/captcha.php';

body();
success(new_captcha());
