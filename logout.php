<?php
// Local mode runs without authentication; redirect legacy logout URLs home.
require_once __DIR__ . '/bootstrap.php';
header('Location: ' . BASE_URL, true, 302);
exit;
