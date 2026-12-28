<?php
// Called when the app opens, to continue a session that is still valid.
require __DIR__ . '/includes/bootstrap.php';

success(['user' => require_login()]);
