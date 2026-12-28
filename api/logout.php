<?php
// Ends the session on the server, so the token stops working at once.
require __DIR__ . '/includes/bootstrap.php';

query('DELETE FROM sessions WHERE token_hash = ?', [token_hash()]);
success();
