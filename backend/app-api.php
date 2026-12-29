<?php
// ---------------------------------------------------------------------------
// App API actions for the KLTG mobile app.
//
// These handlers exist in the app repo but not on the live server, which is why
// the app's home screen, Highlights, About/Contact and Travel Buddy come back
// empty. They live in their own include so that admin/functions.php — which is
// shared with the website's admin panel — only needs a single new line:
//
//     include 'pagefunctions/app-api.php';
//
// Add that alongside the other pagefunctions includes, anywhere AFTER the
// database connection is established ($db). Nothing else in functions.php
// changes.
//
// Requires (see backend/app_tables.sql): siteinfo, home_highlights,
// home_recommendations, highlights_transport, highlights_traveltips,
// travel_buddy_qa, medical_tourism_ps.
// ---------------------------------------------------------------------------

// Read via the envv() helper already defined in functions.php. Set these in the
// server .env — never commit real values.
$gemini_api_key         = envv('GEMINI_API_KEY', '');          // appTravelBuddyAI
$onesignal_app_id       = envv('ONESIGNAL_APP_ID', '');        // send_push_notification
$onesignal_rest_api_key = envv('ONESIGNAL_REST_API_KEY', '');
$push_admin_secret      = envv('PUSH_ADMIN_SECRET', '');


// --- Medical Tourism: Plastic Surgery -------------------------------------
// The app requests this (lib/medicaltourism.dart) but the live server has no
// handler for it, so the 5th tab is empty today.
if (isset($_POST['appMedicalT_ps'])) {
    $myArray = array();
    $query = "SELECT medical_tourism_ps_title as title,medical_tourism_ps_location as location , medical_tourism_ps_image as image , medical_tourism_ps_content as content , medical_tourism_ps_locationurl as locationurl , medical_tourism_ps_hours as hours , medical_tourism_ps_hours as hours FROM medical_tourism_ps ORDER BY medical_tourism_ps_order DESC ";
    $result = mysqli_query($db, $query);

    if ($result) {
        while ($row = mysqli_fetch_assoc($result)) {

            $myArray[] = [
                'title' => urldecode($row['title']),
                'content' => urldecode($row['content']),
                'image' => 'https://www.kltheguide.com.my/' . 'assets/img/medical_tourism/ps/' . urldecode($row['image']),
                'location' => urldecode($row['location']),
                'locationurl' => urldecode($row['locationurl']),
                'hours' => urldecode($row['hours']),
                'phone' => urldecode($row['phone']),
            ];
        }
    }
    echo json_encode($myArray);
}


// --- Push notifications (guarded by PUSH_ADMIN_SECRET) ---------------------
function sendOneSignalNotification($onesignal_app_id, $onesignal_rest_api_key, $title, $message)
{
    $payload = [
        'app_id' => $onesignal_app_id,
        'included_segments' => ['Subscribed Users'],
        'headings' => ['en' => $title],
        'contents' => ['en' => $message],
    ];

    $ch = curl_init('https://onesignal.com/api/v1/notifications');
    curl_setopt($ch, CURLOPT_POST, true);
    curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
    curl_setopt($ch, CURLOPT_HTTPHEADER, [
        'Content-Type: application/json; charset=utf-8',
        'Authorization: Basic ' . $onesignal_rest_api_key,
    ]);
    curl_setopt($ch, CURLOPT_POSTFIELDS, json_encode($payload));
    curl_setopt($ch, CURLOPT_TIMEOUT, 15);
    $response = curl_exec($ch);
    $httpCode = curl_getinfo($ch, CURLINFO_HTTP_CODE);
    $curlError = curl_error($ch);
    curl_close($ch);

    if ($response === false || $httpCode >= 300) {
        error_log('sendOneSignalNotification failed [' . $httpCode . '] ' . $curlError . ' ' . $response);
        return ['error' => 'OneSignal request failed'];
    }

    return json_decode($response, true);
}

if (isset($_POST['send_push_notification'])) {
    if (!$push_admin_secret || !hash_equals($push_admin_secret, (string)($_POST['admin_secret'] ?? ''))) {
        http_response_code(403);
        echo json_encode(['error' => 'Forbidden']);
        exit;
    }

    $title = urldecode($_POST['title'] ?? 'KL The Guide');
    $message = urldecode($_POST['message'] ?? '');

    if ($message === '') {
        http_response_code(400);
        echo json_encode(['error' => 'message is required']);
        exit;
    }

    $result = sendOneSignalNotification($onesignal_app_id, $onesignal_rest_api_key, $title, $message);
    echo json_encode($result);
}


// --- New app content actions ----------------------------------------------
if (isset($_POST['appSiteInfo'])) {
    $myArray = [];
    $query = "SELECT settingname, value FROM siteinfo";
    $result = mysqli_query($db, $query);

    if ($result) {
        while ($row = mysqli_fetch_assoc($result)) {
            $myArray[$row['settingname']] = $row['value'];
        }
    } else {
        error_log('appSiteInfo query failed: ' . mysqli_error($db));
    }

    echo json_encode($myArray);
}


if (isset($_POST['appHomeHighlights'])) {
    $myArray = [];
    $query = "SELECT contentkey, image FROM home_highlights";
    $result = mysqli_query($db, $query);

    if ($result) {
        while ($row = mysqli_fetch_assoc($result)) {
            $myArray[$row['contentkey']] = $row['image'];
        }
    } else {
        error_log('appHomeHighlights query failed: ' . mysqli_error($db));
    }

    echo json_encode($myArray);
}


if (isset($_POST['appHomeRecommendations'])) {
    $myArray = [];
    $query = "SELECT contentkey, image FROM home_recommendations";
    $result = mysqli_query($db, $query);

    if ($result) {
        while ($row = mysqli_fetch_assoc($result)) {
            $myArray[$row['contentkey']] = $row['image'];
        }
    } else {
        error_log('appHomeRecommendations query failed: ' . mysqli_error($db));
    }

    echo json_encode($myArray);
}


if (isset($_POST['appHighlightsTransport'])) {
    $myArray = [];
    $query = "SELECT contentkey, image FROM highlights_transport";
    $result = mysqli_query($db, $query);

    if ($result) {
        while ($row = mysqli_fetch_assoc($result)) {
            $myArray[$row['contentkey']] = $row['image'];
        }
    } else {
        error_log('appHighlightsTransport query failed: ' . mysqli_error($db));
    }

    echo json_encode($myArray);
}


if (isset($_POST['appHighlightsTravelTips'])) {
    $myArray = [];
    $query = "SELECT contentkey, image, link FROM highlights_traveltips";
    $result = mysqli_query($db, $query);

    if ($result) {
        while ($row = mysqli_fetch_assoc($result)) {
            $myArray[$row['contentkey']] = [
                'image' => $row['image'],
                'link' => $row['link'],
            ];
        }
    } else {
        error_log('appHighlightsTravelTips query failed: ' . mysqli_error($db));
    }

    echo json_encode($myArray);
}


if (isset($_POST['appTravelBuddyQA'])) {
    $myArray = [];
    $query = "SELECT patterns, answer, quick FROM travel_buddy_qa ORDER BY id ASC";
    $result = mysqli_query($db, $query);

    if ($result) {
        while ($row = mysqli_fetch_assoc($result)) {
            $myArray[] = [
                'patterns' => json_decode($row['patterns'], true),
                'answer' => $row['answer'],
                'quick' => json_decode($row['quick'], true),
            ];
        }
    } else {
        error_log('appTravelBuddyQA query failed: ' . mysqli_error($db));
    }

    echo json_encode($myArray);
}


// Real conversational AI for Travel Buddy, backed by the Gemini API and
// grounded in the same travel_buddy_qa content used by the keyword-matching
// fallback (lib/services/travel_buddy.dart) so facts stay consistent between
// the two, and admins editing the DB updates both.
if (isset($_POST['appTravelBuddyAI'])) {
    $userMessage = isset($_POST['message']) ? trim(substr($_POST['message'], 0, 2000)) : '';

    if ($userMessage === '') {
        http_response_code(400);
        echo json_encode(['error' => 'message is required']);
        exit;
    }

    $history = [];
    if (isset($_POST['history'])) {
        $decodedHistory = json_decode($_POST['history'], true);
        if (is_array($decodedHistory)) {
            $history = array_slice($decodedHistory, -8);
        }
    }

    $context = '';
    $qaResult = mysqli_query($db, "SELECT answer FROM travel_buddy_qa ORDER BY id ASC");
    while ($row = mysqli_fetch_assoc($qaResult)) {
        $context .= "- " . $row['answer'] . "\n\n";
    }

    $systemInstruction = "You are KL Buddy, a friendly, upbeat travel assistant for tourists visiting "
        . "Kuala Lumpur and Malaysia. Use the reference facts below as your source of truth for prices, "
        . "hours, locations, and recommendations — don't invent details that contradict them, but you "
        . "can use general travel knowledge for anything they don't cover. Keep replies conversational, "
        . "warm, and concise (under 120 words), use emojis sparingly like the reference examples, and "
        . "occasionally mention 'KL The Guide' when it naturally fits. Always propose 2-3 short "
        . "quickReplies relevant to your answer.\n\nReference facts:\n\n" . $context;

    $contents = [];
    foreach ($history as $turn) {
        if (!isset($turn['role'], $turn['text'])) continue;
        $contents[] = [
            'role' => $turn['role'] === 'bot' ? 'model' : 'user',
            'parts' => [['text' => (string) $turn['text']]],
        ];
    }
    $contents[] = ['role' => 'user', 'parts' => [['text' => $userMessage]]];

    $payload = [
        'systemInstruction' => ['parts' => [['text' => $systemInstruction]]],
        'contents' => $contents,
        'generationConfig' => [
            'responseMimeType' => 'application/json',
            'responseSchema' => [
                'type' => 'OBJECT',
                'properties' => [
                    'answer' => ['type' => 'STRING'],
                    'quickReplies' => [
                        'type' => 'ARRAY',
                        'items' => ['type' => 'STRING'],
                    ],
                ],
                'required' => ['answer', 'quickReplies'],
            ],
        ],
    ];

    $url = 'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=' . $gemini_api_key;

    $ch = curl_init($url);
    curl_setopt($ch, CURLOPT_POST, true);
    curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
    curl_setopt($ch, CURLOPT_HTTPHEADER, ['Content-Type: application/json']);
    curl_setopt($ch, CURLOPT_POSTFIELDS, json_encode($payload));
    curl_setopt($ch, CURLOPT_TIMEOUT, 20);
    $response = curl_exec($ch);
    $httpCode = curl_getinfo($ch, CURLINFO_HTTP_CODE);
    $curlError = curl_error($ch);
    curl_close($ch);

    if ($response === false || $httpCode !== 200) {
        error_log('appTravelBuddyAI: Gemini call failed [' . $httpCode . '] ' . $curlError . ' ' . $response);
        http_response_code(502);
        echo json_encode(['error' => 'AI request failed']);
        exit;
    }

    $decoded = json_decode($response, true);
    $text = $decoded['candidates'][0]['content']['parts'][0]['text'] ?? null;

    if ($text === null) {
        error_log('appTravelBuddyAI: malformed Gemini response ' . $response);
        http_response_code(502);
        echo json_encode(['error' => 'AI response malformed']);
        exit;
    }

    $inner = json_decode($text, true);
    if (!is_array($inner) || !isset($inner['answer'])) {
        echo json_encode(['answer' => $text, 'quickReplies' => []]);
        exit;
    }

    echo json_encode($inner);
}

// --- Bookshop checkout  ----------------------------------------
function app_checkout_fail(string $message, int $code = 400): void
{
    http_response_code($code);
    echo json_encode(['success' => false, 'message' => $message]);
    exit;
}

function app_handle_checkout($db): void
{
    header('Content-Type: application/json');

    // $orderEmail = 'enquiry@bluedale.com.my';
    $orderEmail = 'marliantimufpiarlis01@gmail.com';
 
    $siteRoot = dirname(__DIR__, 2);
    $eastRanges = [[87000, 87999], [88000, 91999], [93000, 98999]];

    $customerName     = trim($_POST['name'] ?? '');
    $customerEmail    = trim($_POST['email'] ?? '');
    $customerPhone    = trim($_POST['phone'] ?? '');
    $customerAddress  = trim($_POST['address'] ?? '');
    $customerState    = trim($_POST['state'] ?? '');
    $customerPostcode = trim($_POST['postcode'] ?? '');

    $posted = json_decode($_POST['items'] ?? '[]', true);
    $orderQuantities = [];
    foreach (is_array($posted) ? $posted : [] as $it) {
        $id = (int) ($it['ebook_id'] ?? 0);
        $qty = max(1, (int) ($it['quantity'] ?? 1));
        if ($id > 0) {
            $orderQuantities[$id] = ($orderQuantities[$id] ?? 0) + $qty;
        }
    }
    if (!$orderQuantities) {
        app_checkout_fail('Your basket is empty.');
    }

    if ($customerName === '' || !filter_var($customerEmail, FILTER_VALIDATE_EMAIL)
        || $customerPhone === '' || $customerAddress === '' || $customerState === '') {
        app_checkout_fail('Please complete all customer details.');
    }
    if (!preg_match('/^\d{5}$/', $customerPostcode)) {
        app_checkout_fail('Please enter a valid 5-digit postcode.');
    }
    $isEast = false;
    foreach ($eastRanges as [$min, $max]) {
        if ((int) $customerPostcode >= $min && (int) $customerPostcode <= $max) {
            $isEast = true;
        }
    }
    $regionLabel = $isEast ? 'East Malaysia' : 'Peninsular';

    $receipt = $_FILES['receipt'] ?? null;
    $receiptType = $receipt && is_file($receipt['tmp_name'] ?? '') ? mime_content_type($receipt['tmp_name']) : '';
    $extMap = ['image/jpeg' => 'jpg', 'image/png' => 'png', 'application/pdf' => 'pdf'];
    if (!$receipt || $receipt['error'] !== UPLOAD_ERR_OK || !isset($extMap[$receiptType]) || $receipt['size'] > 5 * 1024 * 1024) {
        app_checkout_fail('Please upload a JPG, PNG, or PDF payment receipt up to 5 MB.');
    }

    $orderBooks = [];
    $stmt = mysqli_prepare($db, "SELECT ebook_id, ebook_name, ebook_category, stock_quantity FROM ebook WHERE ebook_id = ? LIMIT 1");
    foreach ($orderQuantities as $id => $qty) {
        mysqli_stmt_bind_param($stmt, 'i', $id);
        mysqli_stmt_execute($stmt);
        $row = mysqli_stmt_get_result($stmt)->fetch_assoc();
        if (!$row) {
            app_checkout_fail('A book in your basket is no longer available.');
        }
        $available = max(0, (int) $row['stock_quantity']);
        if ($qty > $available) {
            app_checkout_fail($available < 1
                ? $row['ebook_name'] . ' is sold out.'
                : 'Only ' . $available . ' copy/copies of ' . $row['ebook_name'] . ' are available.');
        }
        $orderBooks[$id] = $row;
    }
    mysqli_stmt_close($stmt);

    $orderTotal = 0.0;
    $unitPrices = [];
    foreach ($orderBooks as $id => $b) {
        $other = $b['ebook_category'] === 'OtherBooks';
        $unit = $other ? ($isEast ? 179.90 : 159.90) : ($isEast ? 22.90 : 17.90);
        $unitPrices[$id] = $unit;
        $orderTotal += $unit * $orderQuantities[$id];
    }

    $orderNumber = date('Ymd') . '-' . strtoupper(bin2hex(random_bytes(4)));
    $receiptRelative = 'assets/payment_receipts/' . date('Y/m') . '/' . bin2hex(random_bytes(16)) . '.' . $extMap[$receiptType];
    $receiptAbsolute = $siteRoot . '/' . $receiptRelative;

    mysqli_begin_transaction($db);
    $stockUpdate = mysqli_prepare($db, "UPDATE ebook SET stock_quantity = stock_quantity - ? WHERE ebook_id = ? AND stock_quantity >= ?");
    foreach ($orderQuantities as $id => $qty) {
        mysqli_stmt_bind_param($stockUpdate, 'iii', $qty, $id, $qty);
        mysqli_stmt_execute($stockUpdate);
        if (mysqli_stmt_affected_rows($stockUpdate) !== 1) {
            mysqli_rollback($db);
            app_checkout_fail('Some requested quantities are no longer available. Please review your basket.');
        }
    }
    mysqli_stmt_close($stockUpdate);

    try {
        $dir = dirname($receiptAbsolute);
        if (!is_dir($dir) && !mkdir($dir, 0775, true)) {
            throw new RuntimeException('Could not create the payment receipt directory.');
        }
        if (!move_uploaded_file($receipt['tmp_name'], $receiptAbsolute)) {
            throw new RuntimeException('Could not store the payment receipt.');
        }

        $orderInsert = mysqli_prepare($db, "INSERT INTO bookshop_orders (order_number, customer_name, customer_email, customer_phone, delivery_address, postcode, state, delivery_region, total_amount, receipt_path, order_status, payment_status) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'Confirmed', 'Receipt Submitted')");
        if (!$orderInsert) {
            throw new RuntimeException('Could not prepare the order record.');
        }
        $totalDecimal = number_format($orderTotal, 2, '.', '');
        mysqli_stmt_bind_param($orderInsert, 'ssssssssds', $orderNumber, $customerName, $customerEmail, $customerPhone, $customerAddress, $customerPostcode, $customerState, $regionLabel, $totalDecimal, $receiptRelative);
        mysqli_stmt_execute($orderInsert);
        $orderId = mysqli_insert_id($db);
        mysqli_stmt_close($orderInsert);

        $itemInsert = mysqli_prepare($db, "INSERT INTO bookshop_order_items (order_id, ebook_id, book_name, book_category, quantity, unit_price, line_total) VALUES (?, ?, ?, ?, ?, ?, ?)");
        if (!$itemInsert) {
            throw new RuntimeException('Could not prepare the order items.');
        }
        $rows = '<table border="1" cellpadding="6" cellspacing="0"><tr><th>Book</th><th>Quantity</th><th>Unit price</th><th>Line total</th></tr>';
        foreach ($orderBooks as $id => $b) {
            $qty = $orderQuantities[$id];
            $unit = number_format($unitPrices[$id], 2, '.', '');
            $line = number_format($unitPrices[$id] * $qty, 2, '.', '');
            mysqli_stmt_bind_param($itemInsert, 'iissidd', $orderId, $id, $b['ebook_name'], $b['ebook_category'], $qty, $unit, $line);
            mysqli_stmt_execute($itemInsert);
            $rows .= '<tr><td>' . htmlspecialchars($b['ebook_name'], ENT_QUOTES, 'UTF-8') . '</td><td>' . $qty
                . '</td><td>RM ' . $unit . ' (' . $regionLabel . ')</td><td>RM ' . $line . '</td></tr>';
        }
        $rows .= '</table>';
        mysqli_stmt_close($itemInsert);
        mysqli_commit($db);
    } catch (Throwable $e) {
        mysqli_rollback($db);
        if (is_file($receiptAbsolute)) {
            unlink($receiptAbsolute);
        }
        error_log('appCheckout order storage failed: ' . $e->getMessage());
        app_checkout_fail('We could not record your order. Please try again or contact us.', 500);
    }

    $notificationSent = false;
    try {
        $esc = function ($v) {
        return htmlspecialchars($v, ENT_QUOTES, 'UTF-8');
};       $html = '<h2>Book payment</h2>' . $rows
            . '<p><strong>Order total:</strong> RM ' . number_format($orderTotal, 2) . '</p>'
            . '<p><strong>Order number:</strong> ' . $esc($orderNumber) . '</p>'
            . '<p><strong>Name:</strong> ' . $esc($customerName) . '<br>'
            . '<strong>Email:</strong> ' . $esc($customerEmail) . '<br>'
            . '<strong>Phone:</strong> ' . $esc($customerPhone) . '<br>'
            . '<strong>Postcode:</strong> ' . $esc($customerPostcode) . '<br>'
            . '<strong>State:</strong> ' . $esc($customerState) . '<br>'
            . '<strong>Delivery address:</strong><br>' . nl2br($esc($customerAddress)) . '</p>';
        $mail = mailer_from_config();
        $mail->addAddress($orderEmail);
        $mail->addReplyTo($customerEmail, $customerName);
        $mail->isHTML(true);
        $mail->Subject = 'Book payment Order Number: ' . $orderNumber;
        $mail->Body = $html;
        $mail->AltBody = strip_tags(str_replace('<br>', "\n", $html));
        $mail->addAttachment($receiptAbsolute, basename($receiptAbsolute));
        $mail->send();
        $notificationSent = true;
    } catch (Throwable $e) {
        error_log('appCheckout notification failed: ' . $e->getMessage());
    }

    echo json_encode([
        'success' => true,
        'message' => 'Order ' . $orderNumber . ' was recorded. '
            . ($notificationSent
                ? 'Your payment receipt was sent successfully.'
                : 'Your order is saved; the email notification could not be sent.'),
    ]);
    exit;
}

if (isset($_POST['appCheckout'])) {
    app_handle_checkout($db);
}


// --- Nearby places ("near me" search) -------------------------------------
// Read-only endpoint. Uses the {table}_mapcoords column ("lat,lng") that the
// place tables already have. Does not touch functions.php or any existing
// endpoint, so the website is unaffected.
//
// POST: appNearbyPlaces=1, lat, lng, category (optional), radius_km (optional,
//       default 5, max 50), limit (optional, default 20, max 50)

if (!function_exists('app_nearby_config')) {
    // table => [category key, image folder]
    // Edit the category keys here to match the app.
    function app_nearby_config(): array
    {
        return [
            'explorekl_hs'        => ['historical', 'assets/img/explorekl/hs/'],
            'explorekl_p'         => ['explore',    'assets/img/explorekl/p/'],
            'explorekl_kl4k'      => ['kids',       'assets/img/explorekl/kl4k/'],
            'explorekl_pwor'      => ['worship',    'assets/img/explorekl/pwor/'],
            'explorekl_nl'        => ['nightlife',  'assets/img/explorekl/nl/'],
            'explorekl_ss'        => ['explore',    'assets/img/explorekl/ss/'],
            'explorekl_wte_sf'    => ['food',       'assets/img/explorekl/wte/sf/'],
            'explorekl_wte_c'     => ['food',       'assets/img/explorekl/wte/c/'],
            'explorekl_wte_r'     => ['food',       'assets/img/explorekl/wte/r/'],
            'place_shop'          => ['shop',       'assets/img/place_to_shop/'],
            'spa'                 => ['spa',        'assets/img/spa/'],
            'medical_tourism_hc'  => ['medical',    'assets/img/medical_tourism/hc/'],
            'medical_tourism_dtl' => ['medical',    'assets/img/medical_tourism/dtl/'],
            'medical_tourism_der' => ['medical',    'assets/img/medical_tourism/der/'],
            'medical_tourism_oph' => ['medical',    'assets/img/medical_tourism/oph/'],
            'medical_tourism_ps'  => ['medical',    'assets/img/medical_tourism/ps/'],
            'accommodation_top'   => ['stay',       'assets/img/accommodation/top/'],
            'accommodation_h'     => ['stay',       'assets/img/accommodation/h/'],
            'accommodation_bh'    => ['stay',       'assets/img/accommodation/bh/'],
            'accommodation_bks'   => ['stay',       'assets/img/accommodation/bks/'],
            'beyondkl_es'         => ['beyond',     'assets/img/beyondkl/es/'],
            'beyondkl_h'          => ['beyond',     'assets/img/beyondkl/h/'],
            'beyondkl_hs'         => ['beyond',     'assets/img/beyondkl/hs/'],
            'beyondkl_w'          => ['beyond',     'assets/img/beyondkl/w/'],
            'beyondkl_i'          => ['beyond',     'assets/img/beyondkl/i/'],
        ];
    }
}

if (!function_exists('app_nearby_parse_coords')) {
    // "3.5719401,101.6950891" -> ['lat' => 3.57.., 'lng' => 101.69..] or null
    function app_nearby_parse_coords($value): ?array
    {
        if ($value === null) return null;
        $v = trim(urldecode((string) $value));
        if (!preg_match('/^(-?\d{1,3}(?:\.\d+)?)\s*,\s*(-?\d{1,3}(?:\.\d+)?)$/', $v, $m)) {
            return null;
        }
        $lat = (float) $m[1];
        $lng = (float) $m[2];
        if ($lat < 0.8 || $lat > 7.5 || $lng < 99.5 || $lng > 119.5) {
            return null; // outside Malaysia
        }
        return ['lat' => $lat, 'lng' => $lng];
    }
}

if (!function_exists('app_nearby_distance_km')) {
    // Haversine distance in km
    function app_nearby_distance_km(float $lat1, float $lng1, float $lat2, float $lng2): float
    {
        $r = 6371.0;
        $dLat = deg2rad($lat2 - $lat1);
        $dLng = deg2rad($lng2 - $lng1);
        $a = sin($dLat / 2) ** 2
            + cos(deg2rad($lat1)) * cos(deg2rad($lat2)) * sin($dLng / 2) ** 2;
        return $r * 2 * atan2(sqrt($a), sqrt(1 - $a));
    }
}

if (!function_exists('app_nearby_table_columns')) {
    function app_nearby_table_columns(mysqli $db, string $table): array
    {
        $cols = [];
        $res = mysqli_query($db, "SHOW COLUMNS FROM `" . str_replace('`', '``', $table) . "`");
        if (!$res) return $cols;
        while ($r = mysqli_fetch_assoc($res)) {
            $cols[$r['Field']] = true;
        }
        mysqli_free_result($res);
        return $cols;
    }
}

if (!function_exists('app_nearby_text')) {
    function app_nearby_text($v): ?string
    {
        if ($v === null) return null;
        $s = trim(urldecode((string) $v));
        return $s === '' ? null : $s;
    }
}

if (isset($_POST['appNearbyPlaces'])) {
    header('Content-Type: application/json; charset=UTF-8');

    try {
        // --- Validate input ---
        $userLat = filter_var($_POST['lat'] ?? null, FILTER_VALIDATE_FLOAT);
        $userLng = filter_var($_POST['lng'] ?? null, FILTER_VALIDATE_FLOAT);

        if (
            $userLat === false || $userLng === false ||
            $userLat < 0.8 || $userLat > 7.5 ||
            $userLng < 99.5 || $userLng > 119.5
        ) {
            http_response_code(400);
            echo json_encode(['error' => 'Invalid or missing location (must be within Malaysia)']);
            exit;
        }

        $radius = filter_var($_POST['radius_km'] ?? 5, FILTER_VALIDATE_FLOAT);
        if ($radius === false || $radius <= 0) $radius = 5;
        $radius = min($radius, 50);

        $limit = (int) ($_POST['limit'] ?? 20);
        if ($limit < 1) $limit = 20;
        $limit = min($limit, 50);

        $config = app_nearby_config();
        $validCategories = array_values(array_unique(array_column($config, 0)));

        $category = strtolower(trim((string) ($_POST['category'] ?? '')));
        if ($category !== '' && !in_array($category, $validCategories, true)) {
            http_response_code(400);
            echo json_encode([
                'error' => 'Unknown category',
                'valid_categories' => $validCategories,
            ]);
            exit;
        }

        // --- Collect places (SELECT only, table names come from config) ---
        $places = [];
        $skipped = [];
        $fields = ['title', 'location', 'locationurl', 'image', 'mapcoords', 'hours', 'phone', 'website'];

        foreach ($config as $table => [$cat, $folder]) {
            if ($category !== '' && $cat !== $category) continue;

            $cols = app_nearby_table_columns($db, $table);
            $p = $table . '_';

            if (!$cols || !isset($cols[$p . 'mapcoords']) || !isset($cols[$p . 'title'])) {
                $skipped[] = $table;
                continue;
            }

            $select = [];
            foreach ($fields as $f) {
                if (isset($cols[$p . $f])) {
                    $select[] = "`{$p}{$f}` AS `{$f}`";
                }
            }

            $sql = "SELECT " . implode(', ', $select)
                . " FROM `{$table}`"
                . " WHERE `{$p}mapcoords` IS NOT NULL AND `{$p}mapcoords` <> ''";

            $res = mysqli_query($db, $sql);
            if (!$res) {
                error_log("appNearbyPlaces query failed on {$table}: " . mysqli_error($db));
                $skipped[] = $table;
                continue;
            }

            while ($row = mysqli_fetch_assoc($res)) {
                $coords = app_nearby_parse_coords($row['mapcoords'] ?? null);
                if (!$coords) continue;

                $image = app_nearby_text($row['image'] ?? null);

                $places[] = [
                    'title'       => app_nearby_text($row['title'] ?? null) ?? '',
                    'category'    => $cat,
                    'image'       => $image ? 'https://www.kltheguide.com.my/' . $folder . $image : null,
                    'location'    => app_nearby_text($row['location'] ?? null),
                    'locationurl' => app_nearby_text($row['locationurl'] ?? null),
                    'hours'       => app_nearby_text($row['hours'] ?? null),
                    'phone'       => app_nearby_text($row['phone'] ?? null),
                    'website'     => app_nearby_text($row['website'] ?? null),
                    'lat'         => $coords['lat'],
                    'lng'         => $coords['lng'],
                    'distance_km' => app_nearby_distance_km($userLat, $userLng, $coords['lat'], $coords['lng']),
                ];
            }
            mysqli_free_result($res);
        }

        // --- Sort and filter ---
        usort($places, function ($a, $b) {
            return $a['distance_km'] <=> $b['distance_km'];
        });

        $within = array_values(array_filter($places, function ($pl) use ($radius) {
            return $pl['distance_km'] <= $radius;
        }));

        $fallback = false;
        if (!$within && $places) {
            // Nothing inside the radius: return the nearest places instead
            $within = $places;
            $fallback = true;
        }

        $results = array_slice($within, 0, $limit);
        foreach ($results as &$r) {
            $r['distance_km'] = round($r['distance_km'], 1);
        }
        unset($r);

        echo json_encode([
            'fallback'       => $fallback,
            'radius_km'      => $radius,
            'count'          => count($results),
            'results'        => $results,
            'skipped_tables' => $skipped,
        ], JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
    } catch (\Throwable $e) {
        error_log('appNearbyPlaces error: ' . $e->getMessage());
        http_response_code(500);
        echo json_encode(['error' => 'Could not load nearby places']);
    }

    exit;
}

if (isset($_POST['appHomeBanners'])) {
    header('Content-Type: application/json; charset=UTF-8');

    try {
        $baseImageUrl = 'https://www.kltheguide.com.my/assets/img/banner/';
        $siteUrl      = 'https://www.kltheguide.com.my/';

        $res = mysqli_query($db, "SELECT * FROM banner");
        if (!$res) {
            error_log('appHomeBanners query failed: ' . mysqli_error($db));
            echo json_encode([]);
            exit;
        }

        $banners = [];
        while ($row = mysqli_fetch_assoc($res)) {
            $mobile  = trim(urldecode((string) ($row['banner_filename2'] ?? '')));
            $desktop = trim(urldecode((string) ($row['banner_filename'] ?? '')));
            $file    = $mobile !== '' ? $mobile : $desktop;

            if ($file === '') continue;

            $url = trim(urldecode((string) ($row['banner_url'] ?? '')));
            if ($url !== '' && !preg_match('~^https?://~i', $url)) {
                // Relative link on the website, e.g. "ebook.php"
                $url = $siteUrl . ltrim($url, '/');
            }

            $banners[] = [
                'name'     => (string) ($row['banner_name'] ?? ''),
                'filename' => $file,
                'image'    => $baseImageUrl . rawurlencode($file),
                'url'      => $url !== '' ? $url : null,
            ];
        }
        mysqli_free_result($res);

        echo json_encode($banners, JSON_UNESCAPED_SLASHES | JSON_UNESCAPED_UNICODE);
    } catch (\Throwable $e) {
        error_log('appHomeBanners error: ' . $e->getMessage());
        http_response_code(500);
        echo json_encode(['error' => 'Could not load banners']);
    }

    exit;
}

// ===========================================================================
// APP AUTH (KL Buddy members) — paste this block at the END of app-api.php
//
// Actions (all POST):
//   appAuthRegister  email, password, display_name, device?
//   appAuthLogin     email, password, device?
//   appAuthGoogle    id_token, device?
//   appAuthMe        (token)
//   appAuthProfile   (token) display_name, age_group, country, state?, interests[]?, newsletter?
//   appAuthLogout    (token)
//
// Token: send as header "Authorization: Bearer <token>"
//        (fallback: POST field "token", for hosts that strip the header).
//
// Reuses auth/auth_lib.php from the website (Google verification, member
// JSON, newsletter link, profile form) so website and app stay consistent.
// Uses tables: members, member_tokens.
// ===========================================================================

const KLA_TOKEN_DAYS = 90;
// Email verify / reset (declared here: PHP top-level consts only exist once their line has run,
// and the register block below already uses them).
const KLA_VERIFY_HOURS = 72;
const KLA_RESET_HOURS  = 1;
const KLA_EMAIL_COOLDOWN_SECONDS = 120;   // one email per purpose per member per 2 minutes

// Loads the website's KL Buddy helpers only when an auth action is called,
// so normal app/website requests are not affected.
// Path assumes: <site root>/admin/pagefunctions/app-api.php
//               <site root>/auth/auth_lib.php
// Adjust if your folders differ.
function kla_boot(): void
{
    require_once dirname(__DIR__, 2) . '/auth/auth_lib.php';
}

function kla_device(): ?string
{
    $d = trim((string)($_POST['device'] ?? ''));
    return $d === '' ? null : mb_substr($d, 0, 100);
}

// Creates a session token for the member. Only the SHA-256 hash is stored.
function kla_issue_token($db, int $memberId): string
{
    $token  = bin2hex(random_bytes(32));
    $hash   = hash('sha256', $token);
    $device = kla_device();
    $days   = KLA_TOKEN_DAYS;

    $stmt = mysqli_prepare($db, "INSERT INTO member_tokens (member_id, token_hash, device, expires_at)
                                 VALUES (?, ?, ?, DATE_ADD(NOW(), INTERVAL ? DAY))");
    mysqli_stmt_bind_param($stmt, 'issi', $memberId, $hash, $device, $days);
    mysqli_stmt_execute($stmt);
    mysqli_stmt_close($stmt);
    return $token;
}

function kla_request_token(): string
{
    $h = $_SERVER['HTTP_AUTHORIZATION'] ?? ($_SERVER['REDIRECT_HTTP_AUTHORIZATION'] ?? '');
    if (preg_match('/^Bearer\s+([a-f0-9]{64})$/i', trim($h), $m)) return strtolower($m[1]);
    $p = (string)($_POST['token'] ?? '');
    return preg_match('/^[a-f0-9]{64}$/i', $p) ? strtolower($p) : '';
}

// Returns the member row for a valid, unexpired token, or null.
function kla_member_from_token($db): ?array
{
    $token = kla_request_token();
    if ($token === '') return null;
    $hash = hash('sha256', $token);

    $stmt = mysqli_prepare($db, "SELECT m.*, t.id AS token_id
                                   FROM member_tokens t
                                   JOIN members m ON m.id = t.member_id
                                  WHERE t.token_hash = ?
                                    AND (t.expires_at IS NULL OR t.expires_at > NOW())
                                  LIMIT 1");
    mysqli_stmt_bind_param($stmt, 's', $hash);
    mysqli_stmt_execute($stmt);
    $row = mysqli_fetch_assoc(mysqli_stmt_get_result($stmt)) ?: null;
    mysqli_stmt_close($stmt);
    if (!$row) return null;

    $tid = (int)$row['token_id'];
    $stmt = mysqli_prepare($db, "UPDATE member_tokens SET last_used_at = NOW() WHERE id = ?");
    mysqli_stmt_bind_param($stmt, 'i', $tid);
    mysqli_stmt_execute($stmt);
    mysqli_stmt_close($stmt);

    unset($row['token_id']);
    return $row;
}

function kla_require_member($db): array
{
    $m = kla_member_from_token($db);
    if (!$m) klb_json(['ok' => false, 'error' => 'Please log in again.'], 401);
    return $m;
}

function kla_member_by_id($db, int $id): ?array
{
    $stmt = mysqli_prepare($db, "SELECT * FROM members WHERE id = ? LIMIT 1");
    mysqli_stmt_bind_param($stmt, 'i', $id);
    mysqli_stmt_execute($stmt);
    $row = mysqli_fetch_assoc(mysqli_stmt_get_result($stmt)) ?: null;
    mysqli_stmt_close($stmt);
    return $row;
}

// Same newsletter link as the website's auth/google.php.
function kla_link_emailsub($db, int $id, string $email): void
{
    $row = klb_emailsub_row($db, $email);
    if (!$row) return;
    $eid = (int)$row['emailsub_id'];
    $stmt = mysqli_prepare($db, "UPDATE members SET emailsub_id = ? WHERE id = ?");
    mysqli_stmt_bind_param($stmt, 'ii', $eid, $id);
    mysqli_stmt_execute($stmt);
    mysqli_stmt_close($stmt);
}

// Member JSON for the app: the website's public fields plus app-only flags.
function kla_member_out($db, array $member): array
{
    $out = klb_member_public($member, $db);
    $out['email_verified'] = !empty($member['email_verified_at']);
    $out['has_password']   = !empty($member['password_hash']);
    return $out;
}

// Google / Apple have already verified the email address.
function kla_mark_verified($db, int $id): void
{
    $stmt = mysqli_prepare($db, "UPDATE members SET email_verified_at = COALESCE(email_verified_at, NOW()) WHERE id = ?");
    if (!$stmt) return;   // column missing: migration not run yet
    mysqli_stmt_bind_param($stmt, 'i', $id);
    mysqli_stmt_execute($stmt);
    mysqli_stmt_close($stmt);
}

// Issues a token and ends the request with the member's public data.
// $isNew = true only when this request created the member (app shows the Welcome screen).
function kla_login_response($db, int $id, bool $isNew = false): void
{
    $member = kla_member_by_id($db, $id);
    if (!$member) klb_json(['ok' => false, 'error' => 'Sign-in is temporarily unavailable.'], 500);

    $token = kla_issue_token($db, $id);
    $completed = (int)$member['profile_completed'] === 1;

    klb_json([
        'ok'                => true,
        'token'             => $token,
        'is_new'            => $isNew,
        'profile_completed' => $completed,
        'show_profile'      => !$completed && (int)$member['profile_skips'] < KLB_MAX_AUTO_PROMPT,
        'member'            => kla_member_out($db, $member),
    ]);
}

function kla_touch_login($db, int $id): void
{
    $stmt = mysqli_prepare($db, "UPDATE members SET last_login = NOW() WHERE id = ?");
    mysqli_stmt_bind_param($stmt, 'i', $id);
    mysqli_stmt_execute($stmt);
    mysqli_stmt_close($stmt);
}


// --- Register (email + password) -------------------------------------------
if (isset($_POST['appAuthRegister'])) {
    kla_boot();

    $email    = strtolower(trim((string)($_POST['email'] ?? '')));
    $password = (string)($_POST['password'] ?? '');
    $name     = trim(preg_replace('/\s+/u', ' ', strip_tags((string)($_POST['display_name'] ?? ''))));

    if (!filter_var($email, FILTER_VALIDATE_EMAIL) || strlen($email) > 255) {
        klb_json(['ok' => false, 'error' => 'Please enter a valid email address.'], 422);
    }
    if (strlen($password) < 8 || strlen($password) > 72) {
        klb_json(['ok' => false, 'error' => 'Password must be 8 to 72 characters.'], 422);
    }
    if ($name === '') $name = strstr($email, '@', true);
    $name = mb_substr($name, 0, 100);

    $hash = password_hash($password, PASSWORD_DEFAULT);

    try {
        $stmt = mysqli_prepare($db, "INSERT INTO members (email, password_hash, display_name, signup_source, created_at, last_login)
                                     VALUES (?, ?, ?, 'app', NOW(), NOW())");
        mysqli_stmt_bind_param($stmt, 'sss', $email, $hash, $name);
        $ok = mysqli_stmt_execute($stmt);
        $errno = mysqli_stmt_errno($stmt);
        $id = (int)mysqli_stmt_insert_id($stmt);
        mysqli_stmt_close($stmt);
    } catch (mysqli_sql_exception $e) {
        $ok = false;
        $errno = $e->getCode();
    }

    if (!$ok) {
        if ((int)$errno === 1062) {
            klb_json(['ok' => false, 'error' => 'This email is already registered. Please log in or continue with Google.'], 409);
        }
        klb_log('app register failed: errno=' . $errno);
        klb_json(['ok' => false, 'error' => 'Registration is temporarily unavailable.'], 500);
    }

    kla_link_emailsub($db, $id, $email);
    $newMember = kla_member_by_id($db, $id);
    if ($newMember) kla_send_verify_email($db, $newMember);   // never blocks registration
    kla_login_response($db, $id, true);
}


// --- Login (email + password) ----------------------------------------------
if (isset($_POST['appAuthLogin'])) {
    kla_boot();

    $email    = strtolower(trim((string)($_POST['email'] ?? '')));
    $password = (string)($_POST['password'] ?? '');

    $stmt = mysqli_prepare($db, "SELECT id, password_hash, google_sub FROM members WHERE email = ? LIMIT 1");
    mysqli_stmt_bind_param($stmt, 's', $email);
    mysqli_stmt_execute($stmt);
    $row = mysqli_fetch_assoc(mysqli_stmt_get_result($stmt)) ?: null;
    mysqli_stmt_close($stmt);

    if ($row && empty($row['password_hash']) && !empty($row['google_sub'])) {
        klb_json(['ok' => false, 'error' => 'This account uses Google sign-in. Please continue with Google.'], 401);
    }
    if (!$row || empty($row['password_hash']) || !password_verify($password, $row['password_hash'])) {
        klb_json(['ok' => false, 'error' => 'Incorrect email or password.'], 401);
    }

    $id = (int)$row['id'];

    if (password_needs_rehash($row['password_hash'], PASSWORD_DEFAULT)) {
        $new = password_hash($password, PASSWORD_DEFAULT);
        $stmt = mysqli_prepare($db, "UPDATE members SET password_hash = ? WHERE id = ?");
        mysqli_stmt_bind_param($stmt, 'si', $new, $id);
        mysqli_stmt_execute($stmt);
        mysqli_stmt_close($stmt);
    }

    kla_touch_login($db, $id);
    kla_login_response($db, $id);
}


// --- Google sign-in (ID token from the app's google_sign_in) ---------------
// The app must request the ID token with serverClientId = the same
// GOOGLE_CLIENT_ID (Web client) the website uses, so the audience matches.
if (isset($_POST['appAuthGoogle'])) {
    kla_boot();

    $credential = (string)($_POST['id_token'] ?? '');
    if ($credential === '' || strlen($credential) > 4096) {
        klb_json(['ok' => false, 'error' => 'Missing Google credential.'], 400);
    }

    try {
        $claims = klb_verify_google_id_token($credential);
    } catch (Throwable $e) {
        klb_log('App Google token rejected: ' . $e->getMessage());
        klb_json(['ok' => false, 'error' => 'We could not verify your Google sign-in. Please try again.'], 401);
    }

    $sub     = substr((string)$claims['sub'], 0, 64);
    $email   = strtolower(trim((string)$claims['email']));
    $name    = trim((string)($claims['name'] ?? ($claims['given_name'] ?? '')));
    if ($name === '') $name = strstr($email, '@', true);
    $name    = mb_substr($name, 0, 100);
    $picture = substr((string)($claims['picture'] ?? ''), 0, 512);
    $picture = preg_match('#^https://#i', $picture) ? $picture : null;

    // 1) by google_sub, 2) fallback by email (same as the website).
    $member = null;
    foreach ([['google_sub', $sub], ['email', $email]] as [$col, $val]) {
        $stmt = mysqli_prepare($db, "SELECT * FROM members WHERE $col = ? LIMIT 1");
        mysqli_stmt_bind_param($stmt, 's', $val);
        mysqli_stmt_execute($stmt);
        $member = mysqli_fetch_assoc(mysqli_stmt_get_result($stmt)) ?: null;
        mysqli_stmt_close($stmt);
        if ($member) break;
    }

    $isNew = false;
    if ($member) {
        $id = (int)$member['id'];
        // When Google is linked to an email/password account for the first time
        // (google_sub still NULL), clear the password: the email was never
        // verified, so whoever set that password may not own the email.
        // password_hash must be set BEFORE google_sub in this statement.
        try {
            $stmt = mysqli_prepare($db, "UPDATE members
                                            SET password_hash = IF(google_sub IS NULL, NULL, password_hash),
                                                google_sub = ?, email = ?, picture_url = ?, last_login = NOW()
                                          WHERE id = ?");
            mysqli_stmt_bind_param($stmt, 'sssi', $sub, $email, $picture, $id);
            $ok = mysqli_stmt_execute($stmt);
            mysqli_stmt_close($stmt);
        } catch (mysqli_sql_exception $e) {
            $ok = false;
        }
        if (!$ok) kla_touch_login($db, $id);
    } else {
        try {
            $stmt = mysqli_prepare($db, "INSERT INTO members (google_sub, email, display_name, picture_url, signup_source, created_at, last_login)
                                         VALUES (?, ?, ?, ?, 'app', NOW(), NOW())");
            mysqli_stmt_bind_param($stmt, 'ssss', $sub, $email, $name, $picture);
            $ok = mysqli_stmt_execute($stmt);
            $id = (int)mysqli_stmt_insert_id($stmt);
            mysqli_stmt_close($stmt);
        } catch (mysqli_sql_exception $e) {
            $ok = false;
        }
        if (!$ok) {
            klb_log('app google insert failed');
            klb_json(['ok' => false, 'error' => 'Sign-in is temporarily unavailable.'], 500);
        }
        $isNew = true;
    }

    kla_mark_verified($db, $id);
    kla_link_emailsub($db, $id, $email);
    kla_login_response($db, $id, $isNew);
}


// --- Current member ---------------------------------------------------------
if (isset($_POST['appAuthMe'])) {
    kla_boot();
    $member = kla_require_member($db);
    $completed = (int)$member['profile_completed'] === 1;
    klb_json([
        'ok'                => true,
        'profile_completed' => $completed,
        'show_profile'      => !$completed && (int)$member['profile_skips'] < KLB_MAX_AUTO_PROMPT,
        'member'            => kla_member_out($db, $member),
    ]);
}


// --- Complete / update profile (same rules as the website) ------------------
if (isset($_POST['appAuthProfile'])) {
    kla_boot();
    $member = kla_require_member($db);
    klb_handle_profile_post($db, $member);   // validates, syncs newsletter, ends with JSON
}


// --- Logout (this device only) ---------------------------------------------
if (isset($_POST['appAuthLogout'])) {
    kla_boot();
    $token = kla_request_token();
    if ($token !== '') {
        $hash = hash('sha256', $token);
        $stmt = mysqli_prepare($db, "DELETE FROM member_tokens WHERE token_hash = ?");
        mysqli_stmt_bind_param($stmt, 's', $hash);
        mysqli_stmt_execute($stmt);
        mysqli_stmt_close($stmt);
    }
    klb_json(['ok' => true]);
}


// ===========================================================================
// EMAIL VERIFICATION + PASSWORD RESET
// Needs: members.email_verified_at, table member_email_tokens (002 migration).
// Links open web pages on the website: /auth/verify.php and /auth/reset.php.
// ===========================================================================

// Creates a one-time email token (only its SHA-256 hash is stored) and
// invalidates older unused tokens of the same purpose.
function kla_create_email_token($db, int $memberId, string $purpose, int $hours): string
{
    $stmt = mysqli_prepare($db, "UPDATE member_email_tokens SET used_at = NOW()
                                  WHERE member_id = ? AND purpose = ? AND used_at IS NULL");
    mysqli_stmt_bind_param($stmt, 'is', $memberId, $purpose);
    mysqli_stmt_execute($stmt);
    mysqli_stmt_close($stmt);

    $token = bin2hex(random_bytes(32));
    $hash  = hash('sha256', $token);
    $stmt = mysqli_prepare($db, "INSERT INTO member_email_tokens (member_id, purpose, token_hash, expires_at)
                                 VALUES (?, ?, ?, DATE_ADD(NOW(), INTERVAL ? HOUR))");
    mysqli_stmt_bind_param($stmt, 'issi', $memberId, $purpose, $hash, $hours);
    mysqli_stmt_execute($stmt);
    mysqli_stmt_close($stmt);
    return $token;
}

function kla_email_recently_sent($db, int $memberId, string $purpose): bool
{
    $secs = KLA_EMAIL_COOLDOWN_SECONDS;
    $stmt = mysqli_prepare($db, "SELECT 1 FROM member_email_tokens
                                  WHERE member_id = ? AND purpose = ?
                                    AND created_at > DATE_SUB(NOW(), INTERVAL ? SECOND) LIMIT 1");
    if (!$stmt) return false;
    mysqli_stmt_bind_param($stmt, 'isi', $memberId, $purpose, $secs);
    mysqli_stmt_execute($stmt);
    $hit = (bool)mysqli_fetch_row(mysqli_stmt_get_result($stmt));
    mysqli_stmt_close($stmt);
    return $hit;
}

function kla_email_html(string $heading, string $text, string $button, string $url, string $note): string
{
    $h = htmlspecialchars($heading, ENT_QUOTES, 'UTF-8');
    $t = htmlspecialchars($text, ENT_QUOTES, 'UTF-8');
    $b = htmlspecialchars($button, ENT_QUOTES, 'UTF-8');
    $u = htmlspecialchars($url, ENT_QUOTES, 'UTF-8');
    $n = htmlspecialchars($note, ENT_QUOTES, 'UTF-8');
    return '<div style="background:#F5F6FA;padding:24px 0;font-family:Arial,Helvetica,sans-serif">'
         . '<div style="max-width:480px;margin:0 auto;background:#fff;border-radius:16px;padding:28px">'
         . '<div style="color:#F07D2A;font-size:12px;font-weight:700;letter-spacing:.3px">KL THE GUIDE</div>'
         . '<h1 style="color:#1B1F5E;font-size:22px;margin:8px 0 12px">' . $h . '</h1>'
         . '<p style="color:#464650;font-size:14px;line-height:1.6;margin:0 0 20px">' . $t . '</p>'
         . '<a href="' . $u . '" style="display:inline-block;background:#1B1F5E;color:#fff;text-decoration:none;'
         . 'padding:12px 24px;border-radius:999px;font-weight:700;font-size:14px">' . $b . '</a>'
         . '<p style="color:#777681;font-size:12px;line-height:1.5;margin:20px 0 0">' . $n . '</p>'
         . '<p style="color:#777681;font-size:12px;line-height:1.5;margin:8px 0 0;word-break:break-all">' . $u . '</p>'
         . '</div></div>';
}

function kla_send_mail(string $to, string $name, string $subject, string $html): bool
{
    try {
        $mail = mailer_from_config();
        $mail->addAddress($to, $name);
        $mail->isHTML(true);
        $mail->Subject = $subject;
        $mail->Body    = $html;
        $mail->AltBody = trim(strip_tags(str_replace(['</p>', '</h1>'], "\n", $html)));
        return $mail->send();
    } catch (Throwable $e) {
        klb_log('app auth mail failed: ' . $e->getMessage());
        return false;
    }
}

// Sends the verification email unless already verified or sent in the last 2 minutes.
// Returns true if sent (or nothing to do). Never throws.
function kla_send_verify_email($db, array $member): bool
{
    if (!empty($member['email_verified_at'])) return true;
    $id = (int)$member['id'];
    if (kla_email_recently_sent($db, $id, 'verify')) return true;

    try {
        $token = kla_create_email_token($db, $id, 'verify', KLA_VERIFY_HOURS);
    } catch (Throwable $e) {
        klb_log('verify token failed: ' . $e->getMessage());   // e.g. migration not run yet
        return false;
    }
    $url = app_base_url() . '/auth/verify.php?t=' . $token;
    $html = kla_email_html(
        'Confirm your email',
        'Hi ' . klb_first_name((string)$member['display_name'], (string)$member['email'])
            . ', please confirm this email address for your KL The Guide account.',
        'Confirm email',
        $url,
        'This link expires in 3 days. If you did not create an account, you can ignore this email.'
    );
    return kla_send_mail((string)$member['email'], (string)$member['display_name'], 'Confirm your KL The Guide email', $html);
}


// --- Forgot password --------------------------------------------------------
// Always answers the same way so nobody can test which emails are registered.
if (isset($_POST['appAuthForgotPassword'])) {
    kla_boot();

    $email = strtolower(trim((string)($_POST['email'] ?? '')));
    if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
        klb_json(['ok' => false, 'error' => 'Please enter a valid email address.'], 422);
    }

    $stmt = mysqli_prepare($db, "SELECT id, email, display_name FROM members WHERE email = ? LIMIT 1");
    mysqli_stmt_bind_param($stmt, 's', $email);
    mysqli_stmt_execute($stmt);
    $m = mysqli_fetch_assoc(mysqli_stmt_get_result($stmt)) ?: null;
    mysqli_stmt_close($stmt);

    if ($m && !kla_email_recently_sent($db, (int)$m['id'], 'reset')) {
        try {
            $token = kla_create_email_token($db, (int)$m['id'], 'reset', KLA_RESET_HOURS);
            $url = app_base_url() . '/auth/reset.php?t=' . $token;
            $html = kla_email_html(
                'Reset your password',
                'We received a request to reset the password for your KL The Guide account.',
                'Set a new password',
                $url,
                'This link expires in 1 hour and can be used once. If you did not ask for this, you can ignore this email — your password stays the same.'
            );
            kla_send_mail((string)$m['email'], (string)$m['display_name'], 'Reset your KL The Guide password', $html);
        } catch (Throwable $e) {
            klb_log('reset token failed: ' . $e->getMessage());
        }
    }

    klb_json(['ok' => true, 'message' => 'If an account exists for this email, we have sent a reset link.']);
}


// --- Resend verification email (signed-in member) ---------------------------
if (isset($_POST['appAuthResendVerify'])) {
    kla_boot();
    $member = kla_require_member($db);

    if (!empty($member['email_verified_at'])) {
        klb_json(['ok' => true, 'already_verified' => true]);
    }
    if (kla_email_recently_sent($db, (int)$member['id'], 'verify')) {
        klb_json(['ok' => false, 'error' => 'We just sent an email. Please wait a couple of minutes before trying again.'], 429);
    }
    if (!kla_send_verify_email($db, $member)) {
        klb_json(['ok' => false, 'error' => 'We could not send the email right now. Please try again later.'], 500);
    }
    klb_json(['ok' => true]);
}

// ===========================================================================
// DELETE ACCOUNT (T16)
// App:  appAuthDeleteAccount (token) confirm=DELETE, password (if the member has one),
//       unsubscribe_newsletter=1 (optional)
// Web:  /auth/delete-account.php (request by email → confirm link), required by Google Play.
// Deletes the members row; member_tokens and member_email_tokens go with it (ON DELETE CASCADE).
// Book orders (bookshop_orders) are kept: they are sales records, not linked to the member id.
// ===========================================================================

function kla_delete_member($db, array $member, bool $unsubscribeNewsletter): bool
{
    $id = (int)$member['id'];

    if ($unsubscribeNewsletter) {
        try {
            klb_sync_newsletter($db, $member, 0, (string)($member['country'] ?? ''));
        } catch (Throwable $e) {
            klb_log('delete account: newsletter unsubscribe failed for member ' . $id . ': ' . $e->getMessage());
        }
    }

    if (!empty($member['apple_sub'])) {
        // TODO (needs Apple .p8 key): revoke the Sign in with Apple token here.
        klb_log('delete account: Apple token revoke pending for member ' . $id);
    }

    $stmt = mysqli_prepare($db, "DELETE FROM members WHERE id = ?");
    mysqli_stmt_bind_param($stmt, 'i', $id);
    $ok = mysqli_stmt_execute($stmt) && mysqli_stmt_affected_rows($stmt) === 1;
    mysqli_stmt_close($stmt);

    klb_log('delete account: member ' . $id . ($ok ? ' deleted' : ' NOT deleted'));
    return $ok;
}

if (isset($_POST['appAuthDeleteAccount'])) {
    kla_boot();
    $member = kla_require_member($db);

    if ((string)($_POST['confirm'] ?? '') !== 'DELETE') {
        klb_json(['ok' => false, 'error' => 'Please confirm that you want to delete your account.'], 422);
    }
    // Members with a password must re-enter it. Google/Apple-only members are
    // already proven by their signed-in token.
    if (!empty($member['password_hash'])
        && !password_verify((string)($_POST['password'] ?? ''), $member['password_hash'])) {
        klb_json(['ok' => false, 'error' => 'Incorrect password.'], 401);
    }

    if (!kla_delete_member($db, $member, !empty($_POST['unsubscribe_newsletter']))) {
        klb_json(['ok' => false, 'error' => 'We could not delete your account right now. Please try again later.'], 500);
    }
    klb_json(['ok' => true]);
}

// ===========================================================================
// APP AUTH — Sign in with Apple
// Paste this block at the END of app-api.php (after the app auth block).
//
// Needs:
//   - members.apple_sub column (Step 3 SQL)
//   - APPLE_BUNDLE_ID in the server .env, e.g. APPLE_BUNDLE_ID=com.bluedale.kltheguide
//     (comma-separated list allowed, e.g. "com.bluedale.kltheguide,com.bluedale.kltheguide.signin"
//      if a Services ID is added later for Android/web)
//   - firebase/php-jwt (already used by the website's Google sign-in)
//
// Action (POST):
//   appAuthApple  identity_token, nonce (raw nonce), given_name?, family_name?, device?
//
// Apple only sends the user's name on the FIRST sign-in, so the app must
// forward given_name / family_name from that first credential.
// ===========================================================================

const KLA_APPLE_ISSUER   = 'https://appleid.apple.com';
const KLA_APPLE_JWKS_URL = 'https://appleid.apple.com/auth/keys';
const KLA_APPLE_JWKS_TTL = 21600;   // 6 hours
const KLA_APPLE_JWKS_MIN_REFRESH = 300;

function kla_apple_audiences(): array
{
    $raw = function_exists('envv') ? (string)envv('APPLE_BUNDLE_ID', '') : '';
    return array_values(array_filter(array_map('trim', explode(',', $raw))));
}

function kla_apple_jwks(bool $force = false): ?array
{
    $dir = dirname(__DIR__, 2) . '/cache';
    if (!is_dir($dir) || !is_writable($dir)) $dir = sys_get_temp_dir();
    $file = rtrim($dir, '/\\') . '/kla_apple_jwks.json';

    $cached = null;
    $age = PHP_INT_MAX;
    if (is_readable($file)) {
        $cached = json_decode((string)file_get_contents($file), true);
        $age = time() - (int)filemtime($file);
    }
    $fresh = is_array($cached) && !empty($cached['keys']) && $age < KLA_APPLE_JWKS_TTL;
    if ($fresh && (!$force || $age < KLA_APPLE_JWKS_MIN_REFRESH)) return $cached;

    $body = klb_http_get(KLA_APPLE_JWKS_URL);
    $jwks = $body ? json_decode($body, true) : null;
    if (is_array($jwks) && !empty($jwks['keys'])) {
        @file_put_contents($file, $body, LOCK_EX);
        return $jwks;
    }
    if (is_array($cached) && !empty($cached['keys'])) {
        klb_log('apple: using stale cached keys');
        return $cached;
    }
    return null;
}

// Returns verified claims or throws RuntimeException with a log-safe reason.
function kla_verify_apple_identity_token(string $idToken, string $rawNonce): array
{
    $audiences = kla_apple_audiences();
    if (!$audiences) throw new RuntimeException('config: APPLE_BUNDLE_ID is empty in .env');
    if (!klb_jwt_available()) throw new RuntimeException('config: firebase/php-jwt not found');

    $parts = explode('.', $idToken);
    if (count($parts) !== 3) throw new RuntimeException('token: malformed');

    $header = json_decode(\Firebase\JWT\JWT::urlsafeB64Decode($parts[0]), true);
    if (!is_array($header) || ($header['alg'] ?? '') !== 'RS256' || empty($header['kid'])) {
        throw new RuntimeException('token: unexpected header');
    }
    $kid = (string)$header['kid'];

    $kids = function ($set) {
        return array_map(function ($k) { return (string)($k['kid'] ?? ''); }, $set['keys'] ?? []);
    };
    $jwks = kla_apple_jwks();
    if (!$jwks || !in_array($kid, $kids($jwks), true)) $jwks = kla_apple_jwks(true);
    if (!$jwks || !in_array($kid, $kids($jwks), true)) {
        throw new RuntimeException("certs: apple kid not found: $kid");
    }

    \Firebase\JWT\JWT::$leeway = 60;
    $keys = \Firebase\JWT\JWK::parseKeySet($jwks, 'RS256');

    try {
        $claims = (array)\Firebase\JWT\JWT::decode($idToken, $keys);   // signature, exp, nbf, iat
    } catch (Throwable $e) {
        throw new RuntimeException('jwt: ' . get_class($e) . ': ' . $e->getMessage());
    }

    if (($claims['iss'] ?? '') !== KLA_APPLE_ISSUER) {
        throw new RuntimeException('iss mismatch: ' . ($claims['iss'] ?? '-'));
    }
    $aud = $claims['aud'] ?? '';
    $audList = is_array($aud) ? $aud : [$aud];
    if (!array_intersect($audList, $audiences)) {
        throw new RuntimeException('aud mismatch: actual=' . implode(',', $audList) . ' expected=' . implode(',', $audiences));
    }
    if (empty($claims['sub'])) throw new RuntimeException('token: missing sub');

    // Nonce: the app sends sha256(rawNonce) to Apple and rawNonce to us.
    if ($rawNonce === '' || !hash_equals(hash('sha256', $rawNonce), (string)($claims['nonce'] ?? ''))) {
        throw new RuntimeException('nonce mismatch');
    }

    return $claims;
}


if (isset($_POST['appAuthApple'])) {
    kla_boot();

    $token = (string)($_POST['identity_token'] ?? '');
    $rawNonce = (string)($_POST['nonce'] ?? '');
    if ($token === '' || strlen($token) > 4096) {
        klb_json(['ok' => false, 'error' => 'Missing Apple credential.'], 400);
    }

    try {
        $claims = kla_verify_apple_identity_token($token, $rawNonce);
    } catch (Throwable $e) {
        klb_log('App Apple token rejected: ' . $e->getMessage());
        klb_json(['ok' => false, 'error' => 'We could not verify your Apple sign-in. Please try again.'], 401);
    }

    $sub = substr((string)$claims['sub'], 0, 64);

    // Email may be a private relay address (…@privaterelay.appleid.com). Apple
    // marks it verified; treat it like any other verified email.
    $email = strtolower(trim((string)($claims['email'] ?? '')));
    $verified = $claims['email_verified'] ?? false;
    $emailOk = $email !== '' && ($verified === true || $verified === 'true');

    $given  = trim(strip_tags((string)($_POST['given_name'] ?? '')));
    $family = trim(strip_tags((string)($_POST['family_name'] ?? '')));
    $name   = trim($given . ' ' . $family);

    // 1) by apple_sub, 2) fallback by verified email.
    $member = null;
    $lookups = [['apple_sub', $sub]];
    if ($emailOk) $lookups[] = ['email', $email];
    foreach ($lookups as [$col, $val]) {
        $stmt = mysqli_prepare($db, "SELECT * FROM members WHERE $col = ? LIMIT 1");
        mysqli_stmt_bind_param($stmt, 's', $val);
        mysqli_stmt_execute($stmt);
        $member = mysqli_fetch_assoc(mysqli_stmt_get_result($stmt)) ?: null;
        mysqli_stmt_close($stmt);
        if ($member) break;
    }

    $isNew = false;
    if ($member) {
        $id = (int)$member['id'];
        // First link to an email/password-only account: clear the unverified
        // password (same rule as Google). password_hash must come BEFORE apple_sub.
        // The email is left as is (Apple may give a relay address).
        try {
            $stmt = mysqli_prepare($db, "UPDATE members
                                            SET password_hash = IF(google_sub IS NULL AND apple_sub IS NULL, NULL, password_hash),
                                                apple_sub = ?, last_login = NOW()
                                          WHERE id = ?");
            mysqli_stmt_bind_param($stmt, 'si', $sub, $id);
            $ok = mysqli_stmt_execute($stmt);
            mysqli_stmt_close($stmt);
        } catch (mysqli_sql_exception $e) {
            $ok = false;
        }
        if (!$ok) kla_touch_login($db, $id);
    } else {
        if (!$emailOk) {
            // Can happen if the user revoked and re-added the app without sharing an email.
            klb_log('App Apple sign-in: new user without verified email, sub=' . $sub);
            klb_json(['ok' => false, 'error' => 'Apple did not share an email address. Please try again or use another sign-in method.'], 422);
        }
        if ($name === '') $name = strstr($email, '@', true);
        $name = mb_substr($name, 0, 100);

        try {
            $stmt = mysqli_prepare($db, "INSERT INTO members (apple_sub, email, display_name, signup_source, created_at, last_login)
                                         VALUES (?, ?, ?, 'app', NOW(), NOW())");
            mysqli_stmt_bind_param($stmt, 'sss', $sub, $email, $name);
            $ok = mysqli_stmt_execute($stmt);
            $id = (int)mysqli_stmt_insert_id($stmt);
            mysqli_stmt_close($stmt);
        } catch (mysqli_sql_exception $e) {
            $ok = false;
        }
        if (!$ok) {
            klb_log('app apple insert failed');
            klb_json(['ok' => false, 'error' => 'Sign-in is temporarily unavailable.'], 500);
        }
        $isNew = true;
    }

    if ($emailOk) {
        kla_mark_verified($db, $id);
        kla_link_emailsub($db, $id, $email);
    }
    kla_login_response($db, $id, $isNew);
}


// --- Weekly free events (T17) ----------------------------------------------
// Separate from the paid `event` table. Self-contained on purpose: this file is
// included before pagefunctions/weekly-events.php, so nothing here depends on it.
//
// Times are Asia/Kuala_Lumpur. "Now" comes from PHP with an explicit zone and is
// passed as a parameter; MySQL NOW() is not used because the server's MySQL and
// PHP zones are not guaranteed to be KL (events would vanish hours early/late).

function kla_weekly_now_sql(): string
{
    return (new DateTimeImmutable('now', new DateTimeZone('Asia/Kuala_Lumpur')))->format('Y-m-d H:i:s');
}

function kla_weekly_iso(?string $v): ?string
{
    if ($v === null || $v === '') return null;
    $d = DateTimeImmutable::createFromFormat('Y-m-d H:i:s', $v, new DateTimeZone('Asia/Kuala_Lumpur'));
    return $d ? $d->format(DATE_ATOM) : null;   // e.g. 2026-12-19T20:00:00+08:00
}

// Members only: kla_require_member() answers 401 and exits for guests / bad tokens.
if (isset($_POST['appWeeklyEvents'])) {
    kla_boot();
    $member = kla_require_member($db);

    $events = [];
    // SELECT * so poster_credit is included once migration 005 has run (and nothing breaks before).
    $stmt = mysqli_prepare($db, "SELECT *
                                 FROM weekly_events
                                 WHERE status = 'published' AND end_at >= ?
                                 ORDER BY start_at ASC, id ASC");
    if ($stmt) {
        $now = kla_weekly_now_sql();
        mysqli_stmt_bind_param($stmt, 's', $now);
        if (mysqli_stmt_execute($stmt)) {
            $res = mysqli_stmt_get_result($stmt);
            while ($row = mysqli_fetch_assoc($res)) {
                $img = basename((string) $row['image']);
                $hasImg = ($img !== '' && $img !== '.' && $img !== '..');
                $imgUrl = $hasImg ? app_base_url() . '/assets/img/weekly_event/' . rawurlencode($img) : null;
                // 300 px WebP thumb (same name in thumb/); older events without one fall back to the full image.
                $thumbUrl = ($hasImg && is_file(dirname(__DIR__, 2) . '/assets/img/weekly_event/thumb/' . $img))
                    ? app_base_url() . '/assets/img/weekly_event/thumb/' . rawurlencode($img) : $imgUrl;
                $events[] = [
                    'id'           => (int) $row['id'],
                    'title'        => $row['title'],
                    'description'  => $row['description'] ?? '',
                    'image'        => $imgUrl,
                    'image_thumb'  => $thumbUrl,
                    'poster_credit'=> $row['poster_credit'] ?? null,
                    'venue'        => $row['venue'] ?? '',
                    'location_url' => $row['location_url'] ?? '',
                    'lat'          => $row['lat'] !== null ? (float) $row['lat'] : null,
                    'lng'          => $row['lng'] !== null ? (float) $row['lng'] : null,
                    'category'     => $row['category'] ?? '',
                    'start_at'     => kla_weekly_iso($row['start_at']),
                    'end_at'       => kla_weekly_iso($row['end_at']),
                    'created_at'   => kla_weekly_iso($row['created_at']),
                    'updated_at'   => kla_weekly_iso($row['updated_at']),
                ];
            }
        } else {
            error_log('appWeeklyEvents query failed: ' . mysqli_stmt_error($stmt));
        }
        mysqli_stmt_close($stmt);
    } else {
        error_log('appWeeklyEvents prepare failed: ' . mysqli_error($db));
    }

    header('Content-Type: application/json; charset=UTF-8');
    header('Cache-Control: no-store');
    echo json_encode($events, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
    exit;
}

// Public teaser for guests: only the number of the same events, no details.
if (isset($_POST['appWeeklyEventsCount'])) {
    $count = 0;
    $stmt = mysqli_prepare($db, "SELECT COUNT(*) FROM weekly_events WHERE status = 'published' AND end_at >= ?");
    if ($stmt) {
        $now = kla_weekly_now_sql();
        mysqli_stmt_bind_param($stmt, 's', $now);
        if (mysqli_stmt_execute($stmt)) {
            mysqli_stmt_bind_result($stmt, $count);
            mysqli_stmt_fetch($stmt);
        } else {
            error_log('appWeeklyEventsCount query failed: ' . mysqli_stmt_error($stmt));
        }
        mysqli_stmt_close($stmt);
    } else {
        error_log('appWeeklyEventsCount prepare failed: ' . mysqli_error($db));
    }

    header('Content-Type: application/json; charset=UTF-8');
    echo json_encode(['count' => (int) $count]);
    exit;
}



// --- E-book file for the app ----------------------------------------------------
// appEbookFile: id (POST or GET), optional member token (Authorization: Bearer <token>, or POST "token").
//   member -> optimized full PDF (fallback: original)
//   guest  -> preview PDF, first EBOOK_PREVIEW_PAGES pages, cached (fallback: the optimized full PDF;
//             the app then limits the pages itself, see X-Ebook-Access)
// Streams with Content-Length, ETag/Last-Modified and Range (206), Cache-Control: private.
// Response headers for the app:
//   X-Ebook-Access: full | preview | limited   (limited = full file sent to a guest: show only X-Ebook-Preview-Pages)
//   X-Ebook-Preview-Pages: N
// Files are looked up by id in the DB; no path ever comes from the request or goes into a response.
if (isset($_POST['appEbookFile']) || isset($_GET['appEbookFile'])) {
    require_once dirname(__DIR__, 2) . '/includes/ebook_access.php';
    kla_boot();

    $fail = function (int $code, string $msg) {
        while (ob_get_level()) ob_end_clean();
        http_response_code($code);
        header('Content-Type: application/json; charset=UTF-8');
        header('Cache-Control: no-store');
        echo json_encode(['ok' => false, 'error' => $msg]);
        exit;
    };

    $ebookId = (int) ($_POST['id'] ?? $_GET['id'] ?? 0);
    $ebook = $ebookId > 0 ? ebook_get($db, $ebookId) : null;
    if (!$ebook) $fail(404, 'E-book not found.');

    $member = kla_member_from_token($db);   // null = guest (no error: guests get the preview)
    if (session_status() === PHP_SESSION_ACTIVE) session_write_close();   // don't hold the session during a long download

    if (!ebook_source_path($ebook)) {
        if (!empty($ebook['ebook_filename'])) ebook_log_missing_source($ebook);
        $fail(404, 'The PDF for this e-book is not available.');
    }

    $access = 'full';
    if ($member) {
        $path = ebook_best_full_path($ebook);
        $name = ebook_download_name($ebook);
    } else {
        $path = ebook_preview_path($ebook);   // built + cached on first request (from the optimized copy if any)
        $access = 'preview';
        $name = ebook_download_name($ebook, ' (preview)');
        if (!$path) {
            $path = ebook_best_full_path($ebook);
            $access = 'limited';
            $name = ebook_download_name($ebook);
        }
    }
    if (!$path || !is_file($path)) $fail(404, 'The PDF for this e-book is not available.');

    header('X-Ebook-Access: ' . $access);
    header('X-Ebook-Preview-Pages: ' . (int) EBOOK_PREVIEW_PAGES);
    header('Vary: Authorization');
    ebook_stream_pdf($path, $name, false, true);   // exits
}

// ===========================================================================
//
// Points are a ledger: one row per award, balance = SUM(amount).
// Points are ONLY awarded by the server (kla_award_points), never by the app.
// The app can only read its own balance and history.
//
// Actions (POST, member token required):
//   appPointsBalance   -> { ok, balance }
//   appPointsHistory   limit? (1-50, default 20), offset? (default 0)
//                      -> { ok, balance, items: [{source, amount, created_at}], has_more }
// ===========================================================================

const KLA_POINTS_HISTORY_MAX = 50;

function kla_points_now_sql(): string
{
    return (new DateTimeImmutable('now', new DateTimeZone('Asia/Kuala_Lumpur')))->format('Y-m-d H:i:s');
}

function kla_points_iso(?string $v): ?string
{
    if ($v === null || $v === '') return null;
    $d = DateTimeImmutable::createFromFormat('Y-m-d H:i:s', $v, new DateTimeZone('Asia/Kuala_Lumpur'));
    return $d ? $d->format(DATE_ATOM) : null;   // e.g. 2026-12-22T14:30:00+08:00
}

// Awards points once. Server-side only: call it from other actions (e.g. quiz submit in T26).
// Returns true if this award is new, false if it was already given (or on error).
// The UNIQUE key (member_id, source, source_ref) makes repeated calls safe.
function kla_award_points($db, int $memberId, string $source, string $sourceRef, int $amount): bool
{
    if ($memberId <= 0 || $amount === 0) return false;
    if (!preg_match('/^[a-z_]{1,32}$/', $source)) return false;
    $sourceRef = mb_substr(trim($sourceRef), 0, 64);
    if ($sourceRef === '') return false;

    try {
        $now = kla_points_now_sql();
        $stmt = mysqli_prepare($db, "INSERT INTO app_points (member_id, source, source_ref, amount, created_at)
                                     VALUES (?, ?, ?, ?, ?)
                                     ON DUPLICATE KEY UPDATE id = id");
        if (!$stmt) {
            error_log('kla_award_points prepare failed: ' . mysqli_error($db));
            return false;
        }
        mysqli_stmt_bind_param($stmt, 'issis', $memberId, $source, $sourceRef, $amount, $now);
        mysqli_stmt_execute($stmt);
        $isNew = mysqli_stmt_affected_rows($stmt) === 1;   // 0 = duplicate, nothing changed
        mysqli_stmt_close($stmt);
        return $isNew;
    } catch (Throwable $e) {
        error_log('kla_award_points failed: ' . $e->getMessage());
        return false;
    }
}

// Returns the balance, or null if it could not be read (never a fake 0).
function kla_points_balance($db, int $memberId): ?int
{
    try {
        $stmt = mysqli_prepare($db, "SELECT COALESCE(SUM(amount), 0) FROM app_points WHERE member_id = ?");
        if (!$stmt) {
            error_log('kla_points_balance prepare failed: ' . mysqli_error($db));
            return null;
        }
        mysqli_stmt_bind_param($stmt, 'i', $memberId);
        if (!mysqli_stmt_execute($stmt)) {
            error_log('kla_points_balance query failed: ' . mysqli_stmt_error($stmt));
            mysqli_stmt_close($stmt);
            return null;
        }
        $balance = null;
        mysqli_stmt_bind_result($stmt, $balance);
        $fetched = mysqli_stmt_fetch($stmt);
        mysqli_stmt_close($stmt);
        return $fetched ? (int) $balance : null;
    } catch (Throwable $e) {
        error_log('kla_points_balance failed: ' . $e->getMessage());
        return null;
    }
}


// --- Balance ----------------------------------------------------------------
if (isset($_POST['appPointsBalance'])) {
    kla_boot();
    $member = kla_require_member($db);
    header('Cache-Control: no-store');
    $balance = kla_points_balance($db, (int) $member['id']);
    if ($balance === null) {
        klb_json(['ok' => false, 'error' => 'Points are temporarily unavailable.'], 500);
    }
    klb_json(['ok' => true, 'balance' => $balance]);
}


// --- History (newest first) ---------------------------------------------------
if (isset($_POST['appPointsHistory'])) {
    kla_boot();
    $member = kla_require_member($db);
    $memberId = (int) $member['id'];

    $limit = (int) ($_POST['limit'] ?? 20);
    if ($limit < 1) $limit = 20;
    $limit = min($limit, KLA_POINTS_HISTORY_MAX);

    $offset = max(0, (int) ($_POST['offset'] ?? 0));
    $offset = min($offset, 100000);

    $items = [];
    $fetch = $limit + 1;   // one extra row tells us if there is another page
    $stmt = mysqli_prepare($db, "SELECT source, amount, created_at
                                   FROM app_points
                                  WHERE member_id = ?
                                  ORDER BY created_at DESC, id DESC
                                  LIMIT ? OFFSET ?");
    if (!$stmt) {
        error_log('appPointsHistory prepare failed: ' . mysqli_error($db));
        klb_json(['ok' => false, 'error' => 'Points are temporarily unavailable.'], 500);
    }
    mysqli_stmt_bind_param($stmt, 'iii', $memberId, $fetch, $offset);
    if (!mysqli_stmt_execute($stmt)) {
        error_log('appPointsHistory query failed: ' . mysqli_stmt_error($stmt));
        mysqli_stmt_close($stmt);
        klb_json(['ok' => false, 'error' => 'Points are temporarily unavailable.'], 500);
    }
    $res = mysqli_stmt_get_result($stmt);
    while ($row = mysqli_fetch_assoc($res)) {
        $items[] = [
            'source'     => $row['source'],
            'amount'     => (int) $row['amount'],
            'created_at' => kla_points_iso($row['created_at']),
        ];
    }
    mysqli_stmt_close($stmt);

    $hasMore = count($items) > $limit;
    if ($hasMore) array_pop($items);

    $balance = kla_points_balance($db, $memberId);
    if ($balance === null) {
        klb_json(['ok' => false, 'error' => 'Points are temporarily unavailable.'], 500);
    }

    header('Cache-Control: no-store');
    klb_json([
        'ok'       => true,
        'balance'  => $balance,
        'items'    => $items,
        'has_more' => $hasMore,
    ]);
}

// ===========================================================================
// Weekly quiz (T26)
//
// One play per member per KL calendar day: QUIZ_QUESTIONS_PER_DAY multiple-choice
// questions (a–d). The member must find the right answer before moving on: a wrong
// pick is marked wrong and they try again (no repeated picks, so with 4 options the
// most wrong picks per question is QUIZ_MAX_WRONG_PER_QUESTION = 3).
//
// Weekly challenge: weeks run Monday–Sunday (KL). challenge_day = days this member
// COMPLETED this week before today + 1, fixed when today's play is created. A missed
// day does not reset it; every Monday starts again at Day 1. challenge_id = week_start
// (the Monday). Day 7 is therefore only possible when all 7 days were played.
//
// Points only through kla_award_points(), when the day's quiz is completed:
//   'quiz'              ref = play id                 QUIZ_POINTS_PER_DAY
//   'quiz_streak_bonus' ref = '{monday}_day3' / _day7 QUIZ_BONUS_DAY3 / QUIZ_BONUS_DAY7
//
// Actions (POST, member token required; guests / bad tokens get 401):
//   appQuizToday                                  -> today's play (created on the first call)
//   appQuizAnswer  play_id, index, option (a–d)   -> { correct, ... }
//
// correct_option is never sent to the app. Explanations are sent only for solved questions.
// Tables: app_quiz_questions, app_quiz_plays (migrations/007_app_quiz.sql), app_points (006).
// Time: KL from PHP (quiz_now()), never MySQL NOW().
// ===========================================================================

const QUIZ_QUESTIONS_PER_DAY      = 3;
const QUIZ_MAX_WRONG_PER_QUESTION = 3;
const QUIZ_POINTS_PER_DAY         = 10;
const QUIZ_BONUS_DAY3             = 20;
const QUIZ_BONUS_DAY7             = 50;
const QUIZ_AVOID_WEEKS            = 4;        // avoid questions seen in the last N weeks when the pool allows
const QUIZ_IMG_FOLDER             = 'quiz';   // assets/img/quiz/
const QUIZ_OPTIONS                = ['a', 'b', 'c', 'd'];

function quiz_tz(): DateTimeZone
{
    static $tz = null;
    return $tz ?: ($tz = new DateTimeZone('Asia/Kuala_Lumpur'));
}

// TEST ONLY — lets a local test pretend "today" is another KL date (POST quiz_test_date=YYYY-MM-DD).
// All three must hold, so it is OFF in production:
//   .env has QUIZ_TEST_DATES=1 (never set it on the server),
//   the request comes from this machine (127.0.0.1 / ::1),
//   the Host is localhost / 127.0.0.1.
function quiz_test_dates_enabled(): bool
{
    if ((string) envv('QUIZ_TEST_DATES', '') !== '1') return false;
    if (!in_array($_SERVER['REMOTE_ADDR'] ?? '', ['127.0.0.1', '::1'], true)) return false;
    $host = strtolower(preg_replace('/:\d+$/', '', (string) ($_SERVER['HTTP_HOST'] ?? '')));
    return in_array($host, ['localhost', '127.0.0.1', '[::1]'], true);
}

// Now in KL. With the test override only the date changes; the clock time is kept.
function quiz_now(): DateTimeImmutable
{
    $now = new DateTimeImmutable('now', quiz_tz());
    if (quiz_test_dates_enabled() && isset($_POST['quiz_test_date'])) {
        $v = (string) $_POST['quiz_test_date'];
        $d = DateTimeImmutable::createFromFormat('!Y-m-d', $v, quiz_tz());
        if ($d && $d->format('Y-m-d') === $v) {
            $now = $d->setTime((int) $now->format('H'), (int) $now->format('i'), (int) $now->format('s'));
        }
    }
    return $now;
}

// Monday 00:00 (KL) of the week containing $day.
function quiz_week_start(DateTimeImmutable $day): DateTimeImmutable
{
    return $day->setTime(0, 0)->modify('-' . ((int) $day->format('N') - 1) . ' days');
}

function quiz_bonus_for_day(int $day): int
{
    if ($day === 3) return QUIZ_BONUS_DAY3;
    if ($day === 7) return QUIZ_BONUS_DAY7;
    return 0;
}

function quiz_bonus_ref(string $weekStart, int $day): string
{
    return $weekStart . '_day' . $day;
}

function quiz_image_url(?string $file): ?string
{
    $file = basename((string) $file);
    if ($file === '' || $file === '.' || $file === '..') return null;
    return app_base_url() . '/assets/img/' . QUIZ_IMG_FOLDER . '/' . rawurlencode($file);
}

// Prepared SELECT. Returns rows, or null on a DB error (logged).
function quiz_rows($db, string $sql, string $types = '', array $params = []): ?array
{
    $stmt = mysqli_prepare($db, $sql);
    if (!$stmt) {
        error_log('[quiz] prepare failed: ' . mysqli_error($db));
        return null;
    }
    if ($types !== '') mysqli_stmt_bind_param($stmt, $types, ...$params);
    if (!mysqli_stmt_execute($stmt)) {
        error_log('[quiz] query failed: ' . mysqli_stmt_error($stmt));
        mysqli_stmt_close($stmt);
        return null;
    }
    $res = mysqli_stmt_get_result($stmt);
    $rows = $res ? mysqli_fetch_all($res, MYSQLI_ASSOC) : [];
    mysqli_stmt_close($stmt);
    return $rows;
}

// Prepared INSERT/UPDATE. Returns [bool ok, int errno, int affected_rows, int insert_id].
function quiz_exec($db, string $sql, string $types, array $params): array
{
    $stmt = mysqli_prepare($db, $sql);
    if (!$stmt) {
        error_log('[quiz] prepare failed: ' . mysqli_error($db));
        return [false, mysqli_errno($db), 0, 0];
    }
    mysqli_stmt_bind_param($stmt, $types, ...$params);
    $ok = mysqli_stmt_execute($stmt);
    $out = [$ok, mysqli_stmt_errno($stmt), (int) mysqli_stmt_affected_rows($stmt), (int) mysqli_stmt_insert_id($stmt)];
    if (!$ok && $out[1] !== 1062) error_log('[quiz] execute failed: ' . mysqli_stmt_error($stmt));
    mysqli_stmt_close($stmt);
    return $out;
}

function quiz_unavailable(): void
{
    klb_json(['ok' => false, 'error' => 'The quiz is temporarily unavailable. Please try again later.'], 500);
}

function quiz_play_ids(array $play): array
{
    $ids = json_decode((string) $play['question_ids'], true);
    return is_array($ids) ? array_map('intval', array_values($ids)) : [];
}

function quiz_play_progress(array $play, int $count): array
{
    $p = json_decode((string) $play['progress'], true);
    $p = is_array($p) ? array_values($p) : [];
    for ($i = 0; $i < $count; $i++) {
        $q = $p[$i] ?? [];
        $p[$i] = [
            'attempts'        => (int) ($q['attempts'] ?? 0),
            'wrong'           => array_values(array_intersect(QUIZ_OPTIONS, (array) ($q['wrong'] ?? []))),
            'solved'          => !empty($q['solved']),
            'right_first_try' => !empty($q['right_first_try']),
        ];
    }
    return array_slice($p, 0, $count);
}

// Question rows by id (active or not: a question disabled mid-day still finishes today's play).
function quiz_questions_by_id($db, array $ids): ?array
{
    if (!$ids) return [];
    $rows = quiz_rows($db, 'SELECT id, question, option_a, option_b, option_c, option_d, correct_option,
                                   explanation, image, category
                              FROM app_quiz_questions
                             WHERE id IN (' . implode(',', array_fill(0, count($ids), '?')) . ')',
        str_repeat('i', count($ids)), $ids);
    if ($rows === null) return null;
    $byId = [];
    foreach ($rows as $r) $byId[(int) $r['id']] = $r;
    foreach ($ids as $id) {
        if (!isset($byId[$id])) {
            error_log('[quiz] question #' . $id . ' is missing');
            return null;
        }
    }
    return $byId;
}

/**
 * Picks today's question ids for a member.
 *   - never a question this member already had this week (Mon–Sun);
 *   - prefer questions not seen in the last QUIZ_AVOID_WEEKS weeks;
 *   - if there are not enough of those, fill up with the least recently seen ones.
 * Returns [?array ids, ?string error].
 */
function quiz_pick_questions($db, int $memberId, DateTimeImmutable $weekStart): array
{
    $active = quiz_rows($db, 'SELECT id FROM app_quiz_questions WHERE is_active = 1');
    if ($active === null) return [null, 'unavailable'];

    $since = $weekStart->modify('-' . (QUIZ_AVOID_WEEKS * 7) . ' days')->format('Y-m-d');
    $history = quiz_rows($db, 'SELECT play_date, week_start, question_ids FROM app_quiz_plays
                                WHERE member_id = ? AND play_date >= ?', 'is', [$memberId, $since]);
    if ($history === null) return [null, 'unavailable'];

    $ws = $weekStart->format('Y-m-d');
    $thisWeek = [];
    $lastSeen = [];   // id => latest play_date in the avoid window
    foreach ($history as $h) {
        foreach (quiz_play_ids($h) as $qid) {
            if ($h['week_start'] === $ws) $thisWeek[$qid] = true;
            if (!isset($lastSeen[$qid]) || $h['play_date'] > $lastSeen[$qid]) $lastSeen[$qid] = $h['play_date'];
        }
    }

    $fresh = $seen = [];
    foreach ($active as $r) {
        $id = (int) $r['id'];
        if (isset($thisWeek[$id])) continue;
        if (isset($lastSeen[$id])) $seen[] = $id; else $fresh[] = $id;
    }
    if (count($fresh) + count($seen) < QUIZ_QUESTIONS_PER_DAY) return [null, 'not_enough'];

    shuffle($fresh);
    $pick = array_slice($fresh, 0, QUIZ_QUESTIONS_PER_DAY);
    if (count($pick) < QUIZ_QUESTIONS_PER_DAY) {
        shuffle($seen);                                                        // random among equally old
        usort($seen, fn($a, $b) => strcmp($lastSeen[$a], $lastSeen[$b]));    // stable sort: oldest first
        $pick = array_merge($pick, array_slice($seen, 0, QUIZ_QUESTIONS_PER_DAY - count($pick)));
    }
    shuffle($pick);
    return [$pick, null];
}

function quiz_play_for_day($db, int $memberId, string $date): ?array
{
    $rows = quiz_rows($db, 'SELECT * FROM app_quiz_plays WHERE member_id = ? AND play_date = ? LIMIT 1', 'is', [$memberId, $date]);
    if ($rows === null) quiz_unavailable();
    return $rows[0] ?? null;
}

// Points actually recorded for one award, or null if there is no such row.
function quiz_points_recorded($db, int $memberId, string $source, string $ref): ?int
{
    $rows = quiz_rows($db, 'SELECT amount FROM app_points WHERE member_id = ? AND source = ? AND source_ref = ? LIMIT 1',
        'iss', [$memberId, $source, $ref]);
    if (!$rows) return null;
    return (int) $rows[0]['amount'];
}

// Base / bonus split of a completed play, read back from the points ledger.
function quiz_points_split($db, array $play): array
{
    $memberId = (int) $play['member_id'];
    $day = (int) $play['challenge_day'];
    $base = quiz_points_recorded($db, $memberId, 'quiz', (string) $play['id']) ?? 0;
    $bonus = quiz_bonus_for_day($day) > 0
        ? (quiz_points_recorded($db, $memberId, 'quiz_streak_bonus', quiz_bonus_ref((string) $play['week_start'], $day)) ?? 0)
        : 0;
    return ['base' => $base, 'bonus' => $bonus, 'total' => $base + $bonus];
}

// The next bonus day still reachable this week, or null. Day N needs N completed days, Mon–Sun.
function quiz_next_bonus(int $challengeDay, bool $todayDone, DateTimeImmutable $today): ?array
{
    $daysLeftAfterToday = 7 - (int) $today->format('N');
    foreach ([3 => QUIZ_BONUS_DAY3, 7 => QUIZ_BONUS_DAY7] as $day => $points) {
        if ($todayDone ? $day <= $challengeDay : $day < $challengeDay) continue;
        $needed = $day - $challengeDay;   // more days to play after today
        if ($needed > $daysLeftAfterToday) continue;
        return [
            'day'      => $day,
            'points'   => $points,
            'date'     => $today->modify('+' . $needed . ' days')->format('Y-m-d'),   // earliest possible
            'is_today' => $needed === 0,
        ];
    }
    return null;
}

function quiz_result(array $play, array $split): array
{
    $d = DateTimeImmutable::createFromFormat('Y-m-d H:i:s', (string) $play['completed_at'], quiz_tz());
    return [
        'score'           => (int) $play['score'],
        'total_questions' => count(quiz_play_ids($play)),
        'challenge_day'   => (int) $play['challenge_day'],
        'points'          => $split,
        'completed_at'    => $d ? $d->format(DATE_ATOM) : null,
    ];
}


// --- Today's quiz ------------------------------------------------------------
if (isset($_POST['appQuizToday'])) {
    kla_boot();
    $member = kla_require_member($db);
    $memberId = (int) $member['id'];

    $now   = quiz_now();
    $today = $now->setTime(0, 0);
    $todaySql = $today->format('Y-m-d');
    $weekStart = quiz_week_start($today);
    $ws = $weekStart->format('Y-m-d');

    $play = quiz_play_for_day($db, $memberId, $todaySql);
    $isNew = false;

    if (!$play) {
        [$ids, $err] = quiz_pick_questions($db, $memberId, $weekStart);
        if ($err === 'not_enough') {
            klb_json(['ok' => false, 'error' => 'Today\'s quiz is not ready yet. Please check back later.'], 503);
        }
        if ($ids === null) quiz_unavailable();

        $done = quiz_rows($db, 'SELECT COUNT(*) AS c FROM app_quiz_plays
                                 WHERE member_id = ? AND week_start = ? AND play_date < ? AND completed_at IS NOT NULL',
            'iss', [$memberId, $ws, $todaySql]);
        if ($done === null) quiz_unavailable();
        $challengeDay = min(7, (int) $done[0]['c'] + 1);

        $progress = array_fill(0, count($ids), ['attempts' => 0, 'wrong' => [], 'solved' => false, 'right_first_try' => false]);
        [$ok, $errno] = quiz_exec($db, 'INSERT INTO app_quiz_plays
                                            (member_id, play_date, week_start, challenge_day, question_ids, current_index, progress, started_at)
                                        VALUES (?, ?, ?, ?, ?, 0, ?, ?)',
            'ississs', [$memberId, $todaySql, $ws, $challengeDay, json_encode($ids), json_encode($progress), $now->format('Y-m-d H:i:s')]);
        if (!$ok && $errno !== 1062) quiz_unavailable();   // 1062: a parallel request created it first
        $isNew = $ok;
        $play = quiz_play_for_day($db, $memberId, $todaySql);
        if (!$play) quiz_unavailable();
    }

    $ids = quiz_play_ids($play);
    $count = count($ids);
    $progress = quiz_play_progress($play, $count);
    $qs = quiz_questions_by_id($db, $ids);
    if ($qs === null || $count === 0) quiz_unavailable();

    $completed = $play['completed_at'] !== null;
    $current = min((int) $play['current_index'], $count);

    $questions = [];
    foreach ($ids as $i => $qid) {
        $q = $qs[$qid];
        $p = $progress[$i];
        $questions[] = [
            'index'         => $i,
            'question'      => $q['question'],
            'options'       => ['a' => $q['option_a'], 'b' => $q['option_b'], 'c' => $q['option_c'], 'd' => $q['option_d']],
            'category'      => $q['category'],
            'image'         => quiz_image_url($q['image']),
            'solved'        => $p['solved'],
            'wrong_options' => $p['wrong'],
            'explanation'   => $p['solved'] ? ($q['explanation'] ?? '') : null,
        ];
    }

    // The week for the 7-dot UI: a day counts as played when its quiz was completed.
    $weekPlays = quiz_rows($db, 'SELECT play_date, completed_at FROM app_quiz_plays WHERE member_id = ? AND week_start = ?',
        'is', [$memberId, $ws]);
    if ($weekPlays === null) quiz_unavailable();
    $doneDates = [];
    foreach ($weekPlays as $wp) {
        if ($wp['completed_at'] !== null) $doneDates[$wp['play_date']] = true;
    }
    $week = [];
    for ($d = 0; $d < 7; $d++) {
        $date = $weekStart->modify('+' . $d . ' days');
        $ds = $date->format('Y-m-d');
        $week[] = [
            'date'     => $ds,
            'day'      => $date->format('D'),
            'played'   => isset($doneDates[$ds]),
            'is_today' => $ds === $todaySql,
            'is_past'  => $ds < $todaySql,
        ];
    }

    $challengeDay = (int) $play['challenge_day'];
    $bonusToday = quiz_bonus_for_day($challengeDay);

    $out = [
        'ok'              => true,
        'status'          => $completed ? 'completed' : 'in_progress',
        'is_new'          => $isNew,
        'play_id'         => (int) $play['id'],
        'play_date'       => $todaySql,
        'week_start'      => $ws,
        'challenge_id'    => $ws,
        'challenge_day'   => $challengeDay,
        'days_played'     => count($doneDates),
        'week'            => $week,
        'total_questions' => $count,
        'current_index'   => $current,
        'current_wrong_options' => (!$completed && $current < $count) ? $progress[$current]['wrong'] : [],
        'max_wrong_per_question' => QUIZ_MAX_WRONG_PER_QUESTION,
        'today_points'    => ['base' => QUIZ_POINTS_PER_DAY, 'bonus' => $bonusToday, 'total' => QUIZ_POINTS_PER_DAY + $bonusToday],
        'next_bonus'      => quiz_next_bonus($challengeDay, $completed, $today),
        'questions'       => $questions,
        'result'          => $completed ? quiz_result($play, quiz_points_split($db, $play)) : null,
    ];
    klb_json($out);
}


// --- Answer one question -------------------------------------------------------
// Runs in a transaction with the play row locked (SELECT ... FOR UPDATE), so a double
// tap is processed one after the other: the second one sees the saved state and
// changes / awards nothing.
if (isset($_POST['appQuizAnswer'])) {
    kla_boot();
    $member = kla_require_member($db);
    $memberId = (int) $member['id'];

    $playId = (int) ($_POST['play_id'] ?? 0);
    $index  = filter_var($_POST['index'] ?? null, FILTER_VALIDATE_INT);
    $option = strtolower(trim((string) ($_POST['option'] ?? '')));
    if ($playId <= 0 || $index === false || $index < 0) {
        klb_json(['ok' => false, 'error' => 'Invalid request.'], 400);
    }
    if (!in_array($option, QUIZ_OPTIONS, true)) {
        klb_json(['ok' => false, 'error' => 'Pick one of the answers a, b, c or d.'], 400);
    }

    $now = quiz_now();
    $todaySql = $now->format('Y-m-d');

    // Every exit below goes through $finish: it commits (or rolls back) before answering.
    $finish = function (array $data, int $code = 200, bool $commit = true) use ($db) {
        $commit ? mysqli_commit($db) : mysqli_rollback($db);
        mysqli_autocommit($db, true);
        klb_json($data, $code);
    };

    if (!mysqli_begin_transaction($db)) quiz_unavailable();
    $rows = quiz_rows($db, 'SELECT * FROM app_quiz_plays WHERE id = ? AND member_id = ? FOR UPDATE', 'ii', [$playId, $memberId]);
    if ($rows === null) $finish(['ok' => false, 'error' => 'The quiz is temporarily unavailable. Please try again later.'], 500, false);
    if (!$rows) $finish(['ok' => false, 'error' => 'Quiz not found.'], 404, false);
    $play = $rows[0];

    $ids = quiz_play_ids($play);
    $count = count($ids);
    if ($index >= $count) $finish(['ok' => false, 'error' => 'Invalid question.'], 400, false);

    $progress = quiz_play_progress($play, $count);
    $qs = quiz_questions_by_id($db, $ids);
    if ($qs === null) $finish(['ok' => false, 'error' => 'The quiz is temporarily unavailable. Please try again later.'], 500, false);
    $q = $qs[$ids[$index]];
    $current = (int) $play['current_index'];
    $challengeDay = (int) $play['challenge_day'];
    $completed = $play['completed_at'] !== null;

    // Already finished (e.g. a double tap on the last answer): saved state, nothing new awarded.
    if ($completed) {
        $balance = kla_points_balance($db, $memberId);
        $finish([
            'ok'               => true,
            'already_answered' => true,
            'correct'          => $option === $q['correct_option'],
            'explanation'      => $q['explanation'] ?? '',
            'wrong_options'    => $progress[$index]['wrong'],
            'current_index'    => $count,
            'completed'        => true,
            'score'            => (int) $play['score'],
            'total_questions'  => $count,
            'challenge_day'    => $challengeDay,
            'week_start'       => $play['week_start'],
            'points'           => quiz_points_split($db, $play),
            'balance'          => $balance,
        ]);
    }

    if ($play['play_date'] !== $todaySql) {
        $finish(['ok' => false, 'error' => 'This quiz has ended. Open today\'s quiz to play.'], 409, false);
    }

    // An earlier question that is already solved: saved state.
    if ($index < $current) {
        $finish([
            'ok'               => true,
            'already_answered' => true,
            'correct'          => $option === $q['correct_option'],
            'explanation'      => $q['explanation'] ?? '',
            'wrong_options'    => $progress[$index]['wrong'],
            'current_index'    => $current,
            'completed'        => false,
        ]);
    }
    if ($index > $current) {
        $finish(['ok' => false, 'error' => 'Answer the current question first.', 'current_index' => $current], 409, false);
    }

    $p = $progress[$index];
    // Same wrong option again (double tap): saved state, not counted again.
    if (in_array($option, $p['wrong'], true)) {
        $finish([
            'ok'               => true,
            'already_answered' => true,
            'correct'          => false,
            'wrong_options'    => $p['wrong'],
            'tries_left'       => max(0, QUIZ_MAX_WRONG_PER_QUESTION - count($p['wrong'])),
            'current_index'    => $current,
            'completed'        => false,
        ]);
    }

    $isCorrect = $option === $q['correct_option'];
    if (!$isCorrect && count($p['wrong']) >= QUIZ_MAX_WRONG_PER_QUESTION) {
        $finish(['ok' => false, 'error' => 'No tries left for this question: pick the remaining answer.', 'wrong_options' => $p['wrong']], 409, false);
    }

    $firstAnswer = $p['attempts'] === 0;
    $p['attempts']++;
    $score = (int) $play['score'];
    if ($isCorrect) {
        $p['solved'] = true;
        $p['right_first_try'] = $firstAnswer;
        if ($firstAnswer) $score++;
        $current = $index + 1;
    } else {
        $p['wrong'][] = $option;
    }
    $progress[$index] = $p;
    $nowSql = $now->format('Y-m-d H:i:s');
    $isLast = $isCorrect && $current >= $count;

    // Question stats: once per play, on the first answer.
    if ($firstAnswer) {
        [$ok] = quiz_exec($db, 'UPDATE app_quiz_questions
                                   SET times_shown = times_shown + 1, times_correct_first_try = times_correct_first_try + ?
                                 WHERE id = ?', 'ii', [$isCorrect ? 1 : 0, $ids[$index]]);
        if (!$ok) $finish(['ok' => false, 'error' => 'The quiz is temporarily unavailable. Please try again later.'], 500, false);
    }

    $points = ['base' => 0, 'bonus' => 0, 'total' => 0];
    if ($isLast) {
        // Award inside the same transaction; each award is then read back, so a failed insert
        // rolls everything back (the member can simply tap again) instead of losing points.
        $awards = [['quiz', (string) $playId, QUIZ_POINTS_PER_DAY, 'base']];
        $bonus = quiz_bonus_for_day($challengeDay);
        if ($bonus > 0) $awards[] = ['quiz_streak_bonus', quiz_bonus_ref((string) $play['week_start'], $challengeDay), $bonus, 'bonus'];
        foreach ($awards as [$source, $ref, $amount, $key]) {
            kla_award_points($db, $memberId, $source, $ref, $amount);
            $recorded = quiz_points_recorded($db, $memberId, $source, $ref);
            if ($recorded === null) {
                error_log('[quiz] award failed: member ' . $memberId . ' ' . $source . ' ' . $ref);
                $finish(['ok' => false, 'error' => 'The quiz is temporarily unavailable. Please try again later.'], 500, false);
            }
            $points[$key] = $recorded;
        }
        $points['total'] = $points['base'] + $points['bonus'];
    }

    [$ok] = quiz_exec($db, 'UPDATE app_quiz_plays
                               SET current_index = ?, progress = ?, score = ?, points_awarded = ?, completed_at = ?
                             WHERE id = ?',
        'isiisi', [$current, json_encode($progress), $score, $points['total'], $isLast ? $nowSql : null, $playId]);
    if (!$ok) $finish(['ok' => false, 'error' => 'The quiz is temporarily unavailable. Please try again later.'], 500, false);

    if (!mysqli_commit($db)) {
        mysqli_rollback($db);
        mysqli_autocommit($db, true);
        quiz_unavailable();
    }
    mysqli_autocommit($db, true);

    if (!$isCorrect) {
        klb_json([
            'ok'            => true,
            'correct'       => false,
            'wrong_options' => $p['wrong'],
            'tries_left'    => max(0, QUIZ_MAX_WRONG_PER_QUESTION - count($p['wrong'])),
            'current_index' => $current,
            'completed'     => false,
        ]);
    }

    $out = [
        'ok'            => true,
        'correct'       => true,
        'right_first_try' => $p['right_first_try'],
        'explanation'   => $q['explanation'] ?? '',
        'wrong_options' => $p['wrong'],
        'current_index' => $current,
        'completed'     => $isLast,
    ];
    if ($isLast) {
        $out += [
            'score'           => $score,
            'total_questions' => $count,
            'challenge_day'   => $challengeDay,
            'week_start'      => $play['week_start'],
            'points'          => $points,
            'balance'         => kla_points_balance($db, $memberId),
        ];
    }
    klb_json($out);
}

// ===========================================================================
// Passport stamps (T30)
//
// Landmarks in app_landmarks; a member collects a stamp by checking in on site.
// The app sends its GPS fix; the SERVER computes the distance (Haversine) and decides.
// One stamp per member per landmark (UNIQUE), so double taps can't stamp or award twice.
//
// Points only through kla_award_points():
//   'stamp'            ref = landmark id   CHECKIN_POINTS
//   'stamp_all_bonus'  ref = 'all'         CHECKIN_ALL_BONUS, once ever, when a check-in
//                                          completes every active landmark (0 = off)
//
// Actions (POST):
//   appStampPlacesPublic                                     (no token) -> places, no stamp status
//   appStampPlaces                                           (member)   -> places + stamped / stamped_at + totals
//   appCheckIn  landmark_id, lat, lng, accuracy_m, is_mock   (member)   -> stamp, or { ok:false, reason }
//
// appCheckIn failure reasons (all ok:false, with a user-facing `error`):
//   invalid (400), not_found (404), qr_only (422), outside_malaysia (422), inaccurate (422), mock (422),
//   too_far (422, + distance_m / radius_m), rate_limited (429), unavailable (500).
//   Guests / bad tokens get 401 from kla_require_member.
//
// Privacy: location is stored only for a successful stamp, as distance_m / accuracy_m
// (never raw lat/lng). Failed attempts store nothing but a rate-limit row (member + time),
// and raw coordinates are never written to the error log.
//
// Each place carries `image` (photo) and `stamp_image` (transparent WebP stamp artwork), both
// absolute URLs or null, and `stamp_color` ("#RRGGBB", e.g. "#1B1F5E", or null).
//
// Partner badges (T31b) reuse all of this: a partner is an app_landmarks row with type = 'partner',
// collected through the same appCheckIn into the same app_stamps table. Differences for partners:
//   - points: 'partner_badge'  ref = landmark id   PARTNER_POINTS (never the all-stamps bonus)
//   - accuracy limit: the place's max_accuracy_m, else PARTNER_DEFAULT_MAX_ACCURACY_M
//     (stamps: max_accuracy_m, else CHECKIN_MAX_ACCURACY_M)
//   - listed by appPartnerBadges / appPartnerBadgesPublic, never by appStampPlaces*
//   - checkin_method 'qr' rejects GPS check-in (reason qr_only, 422). QR itself is not built yet.
//
// Actions (POST), partners:
//   appPartnerBadgesPublic  [category]   (no token) -> partners by category, no collected status
//   appPartnerBadges        [category]   (member)   -> partners + collected / collected_at + totals
//
// Tables: app_landmarks, app_stamps, app_checkin_attempts (migrations/008_app_landmarks.sql;
// stamp_image + stamp_color columns from 009, type / partner columns from 010), app_points (006).
// Time: KL from PHP, never MySQL NOW().
// ===========================================================================

const CHECKIN_DEFAULT_RADIUS_M = 200;
const CHECKIN_POINTS           = 20;
const CHECKIN_ALL_BONUS        = 100;   // 0 = off
const CHECKIN_MAX_ACCURACY_M   = 100;
const CHECKIN_RATE_LIMIT       = 10;    // attempts per member ...
const CHECKIN_RATE_WINDOW_S    = 600;   // ... per 10 minutes
const STAMP_IMG_FOLDER         = 'landmarks';          // assets/img/landmarks/
const STAMP_STAMP_FOLDER       = 'landmarks/stamps';   // assets/img/landmarks/stamps/ (migration 009)
const STAMP_ALL_BONUS_REF      = 'all';
const STAMP_BADGE_FOLDER       = 'landmarks/badges';   // assets/img/landmarks/badges/ (migration 010)
const PARTNER_POINTS                = 20;
const PARTNER_DEFAULT_RADIUS_M      = 100;
const PARTNER_DEFAULT_MAX_ACCURACY_M = 150;

function stamp_tz(): DateTimeZone
{
    static $tz = null;
    return $tz ?: ($tz = new DateTimeZone('Asia/Kuala_Lumpur'));
}

function stamp_image_url(?string $file): ?string
{
    $file = basename((string) $file);
    if ($file === '' || $file === '.' || $file === '..') return null;
    return app_base_url() . '/assets/img/' . STAMP_IMG_FOLDER . '/' . rawurlencode($file);
}

function stamp_stamp_image_url(?string $file): ?string
{
    $file = basename((string) $file);
    if ($file === '' || $file === '.' || $file === '..') return null;
    return app_base_url() . '/assets/img/' . STAMP_STAMP_FOLDER . '/' . rawurlencode($file);
}

function stamp_badge_image_url(?string $file): ?string
{
    $file = basename((string) $file);
    if ($file === '' || $file === '.' || $file === '..') return null;
    return app_base_url() . '/assets/img/' . STAMP_BADGE_FOLDER . '/' . rawurlencode($file);
}

// "#RRGGBB" in upper case, or null if empty / not a valid hex colour.
function stamp_color_out(?string $c): ?string
{
    $c = trim((string) $c);
    return preg_match('/^#[0-9A-Fa-f]{6}$/', $c) ? strtoupper($c) : null;
}

// Prepared SELECT. Returns rows, or null on a DB error (logged, never with coordinates).
function stamp_rows($db, string $sql, string $types = '', array $params = []): ?array
{
    $stmt = mysqli_prepare($db, $sql);
    if (!$stmt) {
        error_log('[stamps] prepare failed: ' . mysqli_error($db));
        return null;
    }
    if ($types !== '') mysqli_stmt_bind_param($stmt, $types, ...$params);
    if (!mysqli_stmt_execute($stmt)) {
        error_log('[stamps] query failed: ' . mysqli_stmt_error($stmt));
        mysqli_stmt_close($stmt);
        return null;
    }
    $res = mysqli_stmt_get_result($stmt);
    $rows = $res ? mysqli_fetch_all($res, MYSQLI_ASSOC) : [];
    mysqli_stmt_close($stmt);
    return $rows;
}

// Prepared INSERT/UPDATE/DELETE. Returns [bool ok, int errno, int affected_rows].
function stamp_exec($db, string $sql, string $types, array $params): array
{
    $stmt = mysqli_prepare($db, $sql);
    if (!$stmt) {
        error_log('[stamps] prepare failed: ' . mysqli_error($db));
        return [false, mysqli_errno($db), 0];
    }
    mysqli_stmt_bind_param($stmt, $types, ...$params);
    $ok = mysqli_stmt_execute($stmt);
    $out = [$ok, mysqli_stmt_errno($stmt), (int) mysqli_stmt_affected_rows($stmt)];
    if (!$ok && $out[1] !== 1062) error_log('[stamps] execute failed: ' . mysqli_stmt_error($stmt));
    mysqli_stmt_close($stmt);
    return $out;
}

function stamp_fail(string $reason, string $error, int $code, array $extra = []): void
{
    klb_json(['ok' => false, 'reason' => $reason, 'error' => $error] + $extra, $code);
}

function stamp_unavailable(): void
{
    stamp_fail('unavailable', 'Check-in is temporarily unavailable. Please try again later.', 500);
}

// Great-circle distance in metres.
function stamp_distance_m(float $lat1, float $lng1, float $lat2, float $lng2): float
{
    $r = 6371000.0;
    $dLat = deg2rad($lat2 - $lat1);
    $dLng = deg2rad($lng2 - $lng1);
    $a = sin($dLat / 2) ** 2 + cos(deg2rad($lat1)) * cos(deg2rad($lat2)) * sin($dLng / 2) ** 2;
    return $r * 2 * atan2(sqrt($a), sqrt(1 - $a));
}

// Same rough Malaysia box as appNearbyPlaces.
function stamp_in_malaysia(float $lat, float $lng): bool
{
    return $lat >= 0.8 && $lat <= 7.5 && $lng >= 99.5 && $lng <= 119.5;
}

// Places the app may show: active AND with coordinates, in sort_order. Null on DB error.
function stamp_places($db): ?array
{
    return stamp_rows($db, 'SELECT id, name, short_description, image, stamp_image, stamp_color, lat, lng, radius_m
                              FROM app_landmarks
                             WHERE type = \'stamp\' AND is_active = 1 AND lat IS NOT NULL AND lng IS NOT NULL
                             ORDER BY sort_order, id');
}

function stamp_place_out(array $p): array
{
    return [
        'id'                => (int) $p['id'],
        'name'              => $p['name'],
        'short_description' => (string) ($p['short_description'] ?? ''),
        'image'             => stamp_image_url($p['image'] ?? null),
        'stamp_image'       => stamp_stamp_image_url($p['stamp_image'] ?? null),
        'stamp_color'       => stamp_color_out($p['stamp_color'] ?? null),
        'lat'               => (float) $p['lat'],
        'lng'               => (float) $p['lng'],
        'radius_m'          => (int) $p['radius_m'],
    ];
}

// Stamps (or partner badges) of this member on the places the app can see: [landmark_id => row].
// $type: 'stamp' or 'partner'. Null on DB error.
function stamp_member_stamps($db, int $memberId, string $type = 'stamp'): ?array
{
    $rows = stamp_rows($db, 'SELECT s.landmark_id, s.stamped_at, s.distance_m, s.accuracy_m
                               FROM app_stamps s
                               JOIN app_landmarks l ON l.id = s.landmark_id
                              WHERE s.member_id = ? AND l.type = ? AND l.is_active = 1 AND l.lat IS NOT NULL AND l.lng IS NOT NULL',
        'is', [$memberId, $type]);
    if ($rows === null) return null;
    $out = [];
    foreach ($rows as $r) $out[(int) $r['landmark_id']] = $r;
    return $out;
}

// [collected, total] over the places of one type the app can see. Null on DB error.
// With the default 'stamp' this is the passport progress that decides the all-stamps bonus.
function stamp_progress($db, int $memberId, string $type = 'stamp'): ?array
{
    $rows = stamp_rows($db, 'SELECT COUNT(*) AS total, COUNT(s.id) AS collected
                               FROM app_landmarks l
                               LEFT JOIN app_stamps s ON s.landmark_id = l.id AND s.member_id = ?
                              WHERE l.type = ? AND l.is_active = 1 AND l.lat IS NOT NULL AND l.lng IS NOT NULL',
        'is', [$memberId, $type]);
    if (!$rows) return null;
    return [(int) $rows[0]['collected'], (int) $rows[0]['total']];
}

// Points recorded in the ledger for one award, or null if none.
function stamp_points_recorded($db, int $memberId, string $source, string $ref): ?int
{
    $rows = stamp_rows($db, 'SELECT amount FROM app_points WHERE member_id = ? AND source = ? AND source_ref = ? LIMIT 1',
        'iss', [$memberId, $source, $ref]);
    if (!$rows) return null;
    return (int) $rows[0]['amount'];
}

function stamp_all_bonus_out($db, int $memberId): array
{
    return [
        'points'  => CHECKIN_ALL_BONUS,
        'awarded' => CHECKIN_ALL_BONUS > 0 && stamp_points_recorded($db, $memberId, 'stamp_all_bonus', STAMP_ALL_BONUS_REF) !== null,
    ];
}

function stamp_out(array $landmark, array $stamp): array
{
    return [
        'landmark_id' => (int) $landmark['id'],
        'type'        => $landmark['type'] ?? 'stamp',
        'name'        => $landmark['name'],
        'stamped_at'  => kla_points_iso($stamp['stamped_at']),
        'distance_m'  => (int) $stamp['distance_m'],
        'accuracy_m'  => (float) $stamp['accuracy_m'],
    ];
}

// Rate limit: CHECKIN_RATE_LIMIT attempts per member per CHECKIN_RATE_WINDOW_S.
// Returns true if this attempt may go ahead (and records it). Fails closed on a DB error.
function stamp_rate_limit_ok($db, int $memberId, DateTimeImmutable $now): ?bool
{
    $nowSql   = $now->format('Y-m-d H:i:s');
    $since    = $now->modify('-' . CHECKIN_RATE_WINDOW_S . ' seconds')->format('Y-m-d H:i:s');
    $pruneSql = $now->modify('-1 day')->format('Y-m-d H:i:s');

    stamp_exec($db, 'DELETE FROM app_checkin_attempts WHERE member_id = ? AND attempted_at < ?', 'is', [$memberId, $pruneSql]);

    $rows = stamp_rows($db, 'SELECT COUNT(*) AS c FROM app_checkin_attempts WHERE member_id = ? AND attempted_at >= ?',
        'is', [$memberId, $since]);
    if ($rows === null) return null;
    if ((int) $rows[0]['c'] >= CHECKIN_RATE_LIMIT) return false;

    [$ok] = stamp_exec($db, 'INSERT INTO app_checkin_attempts (member_id, attempted_at) VALUES (?, ?)', 'is', [$memberId, $nowSql]);
    return $ok ? true : null;
}


// --- Places for guests (locked passport) ----------------------------------------
if (isset($_POST['appStampPlacesPublic'])) {
    kla_boot();
    $places = stamp_places($db);
    if ($places === null) stamp_unavailable();
    klb_json([
        'ok'        => true,
        'places'    => array_map('stamp_place_out', $places),
        'total'     => count($places),
        'all_bonus' => ['points' => CHECKIN_ALL_BONUS],
    ]);
}


// --- Places with this member's stamps ---------------------------------------------
if (isset($_POST['appStampPlaces'])) {
    kla_boot();
    $member = kla_require_member($db);
    $memberId = (int) $member['id'];

    $places = stamp_places($db);
    $stamps = $places === null ? null : stamp_member_stamps($db, $memberId);
    if ($stamps === null) stamp_unavailable();

    $out = [];
    foreach ($places as $p) {
        $s = $stamps[(int) $p['id']] ?? null;
        $out[] = stamp_place_out($p) + [
            'stamped'    => $s !== null,
            'stamped_at' => $s ? kla_points_iso($s['stamped_at']) : null,
        ];
    }
    klb_json([
        'ok'        => true,
        'places'    => $out,
        'collected' => count($stamps),
        'total'     => count($places),
        'all_bonus' => stamp_all_bonus_out($db, $memberId),
    ]);
}


// --- Check in at a landmark ---------------------------------------------------------
if (isset($_POST['appCheckIn'])) {
    kla_boot();
    $member = kla_require_member($db);
    $memberId = (int) $member['id'];
    $now = new DateTimeImmutable('now', stamp_tz());

    $rate = stamp_rate_limit_ok($db, $memberId, $now);
    if ($rate === null) stamp_unavailable();
    if ($rate === false) {
        stamp_fail('rate_limited', 'Too many check-in attempts. Please wait a few minutes and try again.', 429);
    }

    $landmarkId = filter_var($_POST['landmark_id'] ?? null, FILTER_VALIDATE_INT);
    if ($landmarkId === false || $landmarkId <= 0) stamp_fail('invalid', 'Invalid request.', 400);

    $rows = stamp_rows($db, 'SELECT id, type, name, lat, lng, radius_m, checkin_method, max_accuracy_m FROM app_landmarks
                              WHERE id = ? AND is_active = 1 AND lat IS NOT NULL AND lng IS NOT NULL', 'i', [$landmarkId]);
    if ($rows === null) stamp_unavailable();
    if (!$rows) stamp_fail('not_found', 'This place is not available for check-in.', 404);
    $landmark = $rows[0];
    $isPartner   = $landmark['type'] === 'partner';
    $type        = $isPartner ? 'partner' : 'stamp';
    $pointSource = $isPartner ? 'partner_badge' : 'stamp';
    $pointAmount = $isPartner ? PARTNER_POINTS : CHECKIN_POINTS;
    $maxAccuracy = $landmark['max_accuracy_m'] !== null
        ? (int) $landmark['max_accuracy_m']
        : ($isPartner ? PARTNER_DEFAULT_MAX_ACCURACY_M : CHECKIN_MAX_ACCURACY_M);
    $what        = $isPartner ? 'badge' : 'stamp';

    // Already stamped: saved stamp back, nothing awarded, no location needed.
    $sendExisting = function () use ($db, $memberId, $landmark, $type) {
        $saved = stamp_rows($db, 'SELECT stamped_at, distance_m, accuracy_m FROM app_stamps WHERE member_id = ? AND landmark_id = ?',
            'ii', [$memberId, (int) $landmark['id']]);
        if (!$saved) return false;
        $progress = stamp_progress($db, $memberId, $type);
        if ($progress === null) stamp_unavailable();
        klb_json([
            'ok'              => true,
            'already_stamped' => true,
            'stamp'           => stamp_out($landmark, $saved[0]),
            'points'          => ['base' => 0, 'bonus' => 0, 'total' => 0],
            'balance'         => kla_points_balance($db, $memberId),
            'collected'       => $progress[0],
            'total'           => $progress[1],
            'all_bonus'       => stamp_all_bonus_out($db, $memberId),
        ]);
    };
    $sendExisting();

    // QR-only place: GPS check-in is not allowed there.
    if ($landmark['checkin_method'] === 'qr') {
        stamp_fail('qr_only', 'This place uses QR check-in. Scan the QR code at the counter.', 422);
    }

    // Location checks. Raw coordinates are only held in memory for the distance.
    $lat = filter_var($_POST['lat'] ?? null, FILTER_VALIDATE_FLOAT);
    $lng = filter_var($_POST['lng'] ?? null, FILTER_VALIDATE_FLOAT);
    $acc = filter_var($_POST['accuracy_m'] ?? null, FILTER_VALIDATE_FLOAT);
    $mock = filter_var($_POST['is_mock'] ?? null, FILTER_VALIDATE_BOOLEAN, FILTER_NULL_ON_FAILURE);
    if ($lat === false || $lng === false || !is_finite($lat) || !is_finite($lng)
        || abs($lat) > 90 || abs($lng) > 180 || !isset($_POST['is_mock']) || $mock === null) {
        stamp_fail('invalid', 'Invalid location. Please try again.', 400);
    }
    if ($mock) {
        stamp_fail('mock', 'Mock locations aren\'t allowed.', 422);
    }
    if (!stamp_in_malaysia($lat, $lng)) {
        stamp_fail('outside_malaysia', 'Check-in only works in Malaysia.', 422);
    }
    if ($acc === false || !is_finite($acc) || $acc < 0 || $acc > $maxAccuracy) {
        stamp_fail('inaccurate', 'Location not accurate enough — move to an open area and try again', 422);
    }

    $distance = stamp_distance_m($lat, $lng, (float) $landmark['lat'], (float) $landmark['lng']);
    unset($lat, $lng);
    $radius = (int) $landmark['radius_m'];
    $distanceM = (int) round($distance);
    if ($distance > $radius) {
        stamp_fail('too_far', 'You\'re about ' . $distanceM . ' m away. Get within ' . $radius . ' m of ' . $landmark['name'] . ' to collect the ' . $what . '.', 422,
            ['distance_m' => $distanceM, 'radius_m' => $radius]);
    }

    // Stamp + base points in one transaction: a failed award rolls the stamp back, so the member can retry.
    $accuracy = round($acc, 1);
    $nowSql = $now->format('Y-m-d H:i:s');
    if (!mysqli_begin_transaction($db)) stamp_unavailable();
    [$ok, $errno] = stamp_exec($db, 'INSERT INTO app_stamps (member_id, landmark_id, stamped_at, distance_m, accuracy_m) VALUES (?, ?, ?, ?, ?)',
        'iisid', [$memberId, (int) $landmark['id'], $nowSql, $distanceM, $accuracy]);
    if (!$ok) {
        mysqli_rollback($db);
        mysqli_autocommit($db, true);
        if ($errno === 1062) $sendExisting();   // double tap: the other request stamped first
        stamp_unavailable();
    }
    kla_award_points($db, $memberId, $pointSource, (string) $landmark['id'], $pointAmount);
    $base = stamp_points_recorded($db, $memberId, $pointSource, (string) $landmark['id']);
    if ($base === null || !mysqli_commit($db)) {
        error_log('[stamps] award failed: member ' . $memberId . ' landmark ' . (int) $landmark['id']);
        mysqli_rollback($db);
        mysqli_autocommit($db, true);
        stamp_unavailable();
    }
    mysqli_autocommit($db, true);

    // All-places bonus, after the commit so two check-ins finishing at the same time can't both miss it.
    // kla_award_points is idempotent (UNIQUE member/source/ref), so it is given at most once.
    // Stamps only: partner badges never count toward it (stamp_progress('stamp') ignores partners too).
    $progress = stamp_progress($db, $memberId, $type);
    $bonus = 0;
    if (!$isPartner && $progress !== null && CHECKIN_ALL_BONUS > 0 && $progress[1] > 0 && $progress[0] >= $progress[1]) {
        if (kla_award_points($db, $memberId, 'stamp_all_bonus', STAMP_ALL_BONUS_REF, CHECKIN_ALL_BONUS)) {
            $bonus = CHECKIN_ALL_BONUS;
        }
    }

    klb_json([
        'ok'              => true,
        'already_stamped' => false,
        'stamp'           => stamp_out($landmark, ['stamped_at' => $nowSql, 'distance_m' => $distanceM, 'accuracy_m' => $accuracy]),
        'points'          => ['base' => $base, 'bonus' => $bonus, 'total' => $base + $bonus],
        'balance'         => kla_points_balance($db, $memberId),
        'collected'       => $progress[0] ?? null,
        'total'           => $progress[1] ?? null,
        'all_bonus'       => stamp_all_bonus_out($db, $memberId),
    ]);
}


// ===========================================================================
// Partner badges (T31b): lists. Check-in is appCheckIn above (same table, same rules).
// ===========================================================================

// Active partners with coordinates, by category (uncategorised last), then sort order.
// $category: '' = all. Null on DB error.
function partner_places($db, string $category = ''): ?array
{
    $sql = "SELECT id, name, short_description, category, address, review_url, image, badge_image, stamp_color,
                   lat, lng, radius_m, checkin_method
              FROM app_landmarks
             WHERE type = 'partner' AND is_active = 1 AND lat IS NOT NULL AND lng IS NOT NULL";
    if ($category !== '') {
        return stamp_rows($db, $sql . ' AND category = ? ORDER BY sort_order, name, id', 's', [$category]);
    }
    return stamp_rows($db, $sql . ' ORDER BY category IS NULL, category, sort_order, name, id');
}

function partner_place_out(array $p): array
{
    $cat = trim((string) ($p['category'] ?? ''));
    $url = trim((string) ($p['review_url'] ?? ''));
    return [
        'id'                => (int) $p['id'],
        'name'              => $p['name'],
        'short_description' => (string) ($p['short_description'] ?? ''),
        'category'          => $cat !== '' ? $cat : null,
        'address'           => ($a = trim((string) ($p['address'] ?? ''))) !== '' ? $a : null,
        'review_url'        => preg_match('~^https?://~i', $url) ? $url : null,
        'image'             => stamp_image_url($p['image'] ?? null),
        'badge_image'       => stamp_badge_image_url($p['badge_image'] ?? null),
        'stamp_color'       => stamp_color_out($p['stamp_color'] ?? null),
        'lat'               => (float) $p['lat'],
        'lng'               => (float) $p['lng'],
        'radius_m'          => (int) $p['radius_m'],
        'checkin_method'    => $p['checkin_method'] ?? 'gps',
    ];
}

// [{category, count}] in list order (null = uncategorised, last).
function partner_categories(array $out): array
{
    $c = [];
    foreach ($out as $p) {
        $k = $p['category'] ?? '';
        if (!isset($c[$k])) $c[$k] = ['category' => $p['category'], 'count' => 0];
        $c[$k]['count']++;
    }
    return array_values($c);
}

function partner_category_param(): string
{
    return mb_substr(trim((string) ($_POST['category'] ?? '')), 0, 50);
}


// --- Partners for guests ------------------------------------------------------------
if (isset($_POST['appPartnerBadgesPublic'])) {
    kla_boot();
    $places = partner_places($db, partner_category_param());
    if ($places === null) stamp_unavailable();
    $out = array_map('partner_place_out', $places);
    klb_json([
        'ok'         => true,
        'partners'   => $out,
        'categories' => partner_categories($out),
        'total'      => count($out),
        'points'     => PARTNER_POINTS,
    ]);
}


// --- Partners with this member's badges -----------------------------------------------
if (isset($_POST['appPartnerBadges'])) {
    kla_boot();
    $member = kla_require_member($db);
    $memberId = (int) $member['id'];

    $places = partner_places($db, partner_category_param());
    $badges = $places === null ? null : stamp_member_stamps($db, $memberId, 'partner');
    if ($badges === null) stamp_unavailable();

    $out = [];
    $collected = 0;
    foreach ($places as $p) {
        $b = $badges[(int) $p['id']] ?? null;
        if ($b) $collected++;
        $out[] = partner_place_out($p) + [
            'collected'    => $b !== null,
            'collected_at' => $b ? kla_points_iso($b['stamped_at']) : null,
        ];
    }
    klb_json([
        'ok'         => true,
        'partners'   => $out,
        'categories' => partner_categories($out),
        'collected'  => $collected,
        'total'      => count($out),
        'points'     => PARTNER_POINTS,
    ]);
}

// ===========================================================================
// Rewards (T32): mystery vouchers, bought with points, collected at the KLTG office
// ===========================================================================

const CLAIM_COLLECT_DAYS     = 30;
const CLAIM_EXPIRED_REFUND   = false;   // true = refund the points when a claim expires (awaiting confirmation)
const CLAIM_EXPIRED_RESTOCK  = true;    // an uncollected (expired) voucher goes back into its pool
const CLAIM_EXTEND_MAX_DAYS  = 30;      // staff can move collect_by at most this many days past max(current collect_by, today)
const REWARD_REPEAT_WINDOW_S = 10;      // same member + same reward within this many seconds = double tap
const REWARD_IMG_FOLDER      = 'rewards';            // assets/img/rewards/
const REWARD_LOGO_FOLDER     = 'rewards/partners';   // assets/img/rewards/partners/ (WebP)
const REWARD_CODE_CHARS      = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';   // no 0/O, 1/I/L
const REWARD_TEASER_TITLE    = 'Mystery reward';
const REWARD_TYPES           = ['mystery', 'direct'];

function rwd_tz(): DateTimeZone
{
    static $tz = null;
    return $tz ?: ($tz = new DateTimeZone('Asia/Kuala_Lumpur'));
}

// TEST ONLY — lets a local test pretend "today" is another KL date (POST rewards_test_date=YYYY-MM-DD).
// ALL of these must hold, so it is OFF in production and OFF whenever APP_ENV is missing:
//   .env has APP_ENV=local          (missing / anything else = off; never set "local" on the server),
//   .env has REWARDS_TEST_DATES=1   (second opt-in; never set it on the server),
//   the request was not proxied     (no X-Forwarded-* / Forwarded / X-Real-IP / Via / CF-Connecting-IP header:
//                                    behind a proxy REMOTE_ADDR can be 127.0.0.1 for everyone, so it proves nothing),
//   the Host is localhost / 127.0.0.1 and REMOTE_ADDR is loopback.
function rwd_test_dates_enabled(): bool
{
    if (strtolower(trim((string) envv('APP_ENV', ''))) !== 'local') return false;
    if ((string) envv('REWARDS_TEST_DATES', '') !== '1') return false;
    foreach (['HTTP_X_FORWARDED_FOR', 'HTTP_X_FORWARDED_HOST', 'HTTP_X_FORWARDED_PROTO', 'HTTP_FORWARDED',
              'HTTP_X_REAL_IP', 'HTTP_VIA', 'HTTP_CF_CONNECTING_IP', 'HTTP_X_CLIENT_IP'] as $h) {
        if (isset($_SERVER[$h]) && $_SERVER[$h] !== '') return false;
    }
    if (!in_array($_SERVER['REMOTE_ADDR'] ?? '', ['127.0.0.1', '::1'], true)) return false;
    $host = strtolower(preg_replace('/:\d+$/', '', (string) ($_SERVER['HTTP_HOST'] ?? '')));
    return in_array($host, ['localhost', '127.0.0.1', '[::1]'], true);
}

// Now in KL. With the test override only the date changes; the clock time is kept.
function rwd_now(): DateTimeImmutable
{
    $now = new DateTimeImmutable('now', rwd_tz());
    if (rwd_test_dates_enabled() && isset($_POST['rewards_test_date'])) {
        $v = (string) $_POST['rewards_test_date'];
        $d = DateTimeImmutable::createFromFormat('!Y-m-d', $v, rwd_tz());
        if ($d && $d->format('Y-m-d') === $v) {
            $now = $d->setTime((int) $now->format('H'), (int) $now->format('i'), (int) $now->format('s'));
        }
    }
    return $now;
}

function rwd_file_url(string $folder, ?string $file): ?string
{
    $file = basename((string) $file);
    if ($file === '' || $file === '.' || $file === '..') return null;
    return app_base_url() . '/assets/img/' . $folder . '/' . rawurlencode($file);
}

// Prepared SELECT. Returns rows, or null on a DB error (logged).
function rwd_rows($db, string $sql, string $types = '', array $params = []): ?array
{
    $stmt = mysqli_prepare($db, $sql);
    if (!$stmt) {
        error_log('[rewards] prepare failed: ' . mysqli_error($db));
        return null;
    }
    if ($types !== '') mysqli_stmt_bind_param($stmt, $types, ...$params);
    if (!mysqli_stmt_execute($stmt)) {
        error_log('[rewards] query failed: ' . mysqli_stmt_error($stmt));
        mysqli_stmt_close($stmt);
        return null;
    }
    $res = mysqli_stmt_get_result($stmt);
    $rows = $res ? mysqli_fetch_all($res, MYSQLI_ASSOC) : [];
    mysqli_stmt_close($stmt);
    return $rows;
}

// Prepared INSERT/UPDATE. Returns [bool ok, int errno, int affected_rows, int insert_id].
function rwd_exec($db, string $sql, string $types, array $params): array
{
    $stmt = mysqli_prepare($db, $sql);
    if (!$stmt) {
        error_log('[rewards] prepare failed: ' . mysqli_error($db));
        return [false, mysqli_errno($db), 0, 0];
    }
    mysqli_stmt_bind_param($stmt, $types, ...$params);
    $ok = mysqli_stmt_execute($stmt);
    $out = [$ok, mysqli_stmt_errno($stmt), (int) mysqli_stmt_affected_rows($stmt), (int) mysqli_stmt_insert_id($stmt)];
    if (!$ok && $out[1] !== 1062) error_log('[rewards] execute failed: ' . mysqli_stmt_error($stmt));
    mysqli_stmt_close($stmt);
    return $out;
}

// READ COMMITTED for the next transaction: after waiting for a row lock, plain reads (balance,
// earlier claims) see what the other request just committed.
function rwd_begin($db): bool
{
    @mysqli_query($db, 'SET TRANSACTION ISOLATION LEVEL READ COMMITTED');
    return mysqli_begin_transaction($db);
}

function rwd_rollback($db): void
{
    mysqli_rollback($db);
    mysqli_autocommit($db, true);
}

function rwd_fail(string $reason, string $error, int $code, array $extra = []): void
{
    klb_json(['ok' => false, 'reason' => $reason, 'error' => $error] + $extra, $code);
}

function rwd_unavailable(): void
{
    rwd_fail('unavailable', 'Rewards are temporarily unavailable. Please try again later.', 500);
}

// KLTG-XXXX-XXXX from REWARD_CODE_CHARS (31^8 ≈ 850 billion codes).
function rwd_claim_code(): string
{
    $chars = REWARD_CODE_CHARS;
    $max = strlen($chars) - 1;
    $part = function () use ($chars, $max) {
        $s = '';
        for ($i = 0; $i < 4; $i++) $s .= $chars[random_int(0, $max)];
        return $s;
    };
    return 'KLTG-' . $part() . '-' . $part();
}

// Office details from siteinfo, for "collect at our office".
function rwd_office($db): array
{
    $keys = ['office_name', 'address', 'address_map_url', 'phone', 'whatsapp', 'hours_weekday', 'hours_saturday', 'hours_sunday'];
    $rows = rwd_rows($db, 'SELECT settingname, value FROM siteinfo WHERE settingname IN (' . implode(',', array_fill(0, count($keys), '?')) . ')',
        str_repeat('s', count($keys)), $keys) ?? [];
    $s = [];
    foreach ($rows as $r) $s[$r['settingname']] = trim((string) $r['value']);
    $address = $s['address'] ?? '';
    $name = $s['office_name'] ?? '';
    if ($name === '' && $address !== '') $name = trim(strtok(str_replace("\r", '', $address), "\n"));
    $v = fn($k) => ($s[$k] ?? '') !== '' ? $s[$k] : null;
    return [
        'name'     => $name !== '' ? $name : null,
        'address'  => $address !== '' ? $address : null,
        'phone'    => $v('phone'),
        'whatsapp' => $v('whatsapp'),
        'maps_url' => $v('address_map_url'),
        'hours'    => ['weekday' => $v('hours_weekday'), 'saturday' => $v('hours_saturday'), 'sunday' => $v('hours_sunday')],
    ];
}

function rwd_general_terms($db): ?string
{
    $rows = rwd_rows($db, "SELECT value FROM siteinfo WHERE settingname = 'rewards_terms'");
    $t = trim((string) ($rows[0]['value'] ?? ''));
    return $t !== '' ? $t : null;
}

// Live + teaser rewards, with whether each pool has stock today. Null on a DB error.
function rwd_list($db, string $today): ?array
{
    return rwd_rows($db, "SELECT r.*, COALESCE(SUM(i.quantity_left), 0) AS stock
                            FROM app_rewards r
                            LEFT JOIN app_reward_items i
                                   ON i.reward_id = r.id AND i.is_active = 1 AND i.quantity_left > 0
                                  AND (i.partner_valid_until IS NULL OR i.partner_valid_until >= ?)
                           WHERE r.status IN ('live', 'teaser')
                           GROUP BY r.id
                           ORDER BY r.sort_order, r.id", 's', [$today]);
}

// Migration 013 ran: app_rewards.reward_type exists.
function rwd_types_ready($db): bool
{
    static $ok = null;
    if ($ok !== null) return $ok;
    $a = @mysqli_query($db, "SHOW COLUMNS FROM app_rewards LIKE 'reward_type'");
    return $ok = ($a && mysqli_num_rows($a) === 1);
}

// 'mystery' or 'direct' (anything else, or no column yet, = mystery).
function rwd_reward_type(array $r): string
{
    return ($r['reward_type'] ?? 'mystery') === 'direct' ? 'direct' : 'mystery';
}

// The voucher of each direct reward: its first ACTIVE pool item (the admin allows only one item).
// Redeem uses the same rule, so the app is shown exactly what the member gets. [reward_id => row]; null on a DB error.
function rwd_direct_items($db, array $rewardIds): ?array
{
    $rewardIds = array_values(array_unique(array_map('intval', $rewardIds)));
    if (!$rewardIds) return [];
    $rows = rwd_rows($db, 'SELECT * FROM app_reward_items WHERE is_active = 1 AND reward_id IN ('
        . implode(',', array_fill(0, count($rewardIds), '?')) . ') ORDER BY reward_id, id',
        str_repeat('i', count($rewardIds)), $rewardIds);
    if ($rows === null) return null;
    $out = [];
    foreach ($rows as $it) $out[(int) $it['reward_id']] ??= $it;
    return $out;
}

// How many of a direct voucher a member can get today: 0 once past the partner's validity date.
function rwd_item_left(array $it, string $today): int
{
    if ($it['partner_valid_until'] !== null && $it['partner_valid_until'] < $today) return 0;
    return max(0, (int) $it['quantity_left']);
}

// A teaser shows nothing but that something is coming. $balance = null for guests.
// $item = the direct reward's voucher (rwd_direct_items), null for mystery rewards / no active item.
function rwd_reward_out(array $r, ?int $balance, ?array $item = null, string $today = ''): array
{
    if ($r['status'] !== 'live') {
        return ['id' => (int) $r['id'], 'status' => 'teaser', 'title' => REWARD_TEASER_TITLE];
    }
    $cost = (int) $r['points_cost'];
    $type = rwd_reward_type($r);
    $voucher = null;
    if ($type === 'direct') {
        $left = $item ? rwd_item_left($item, $today) : 0;
        $available = $left > 0;
        if ($item) {
            $voucher = [
                'partner_name'        => $item['partner_name'],
                'partner_logo'        => rwd_file_url(REWARD_LOGO_FOLDER, $item['partner_logo']),
                'category'            => $item['category'],
                'voucher_title'       => $item['voucher_title'],
                'voucher_value'       => $item['voucher_value'],
                'how_to_use'          => $item['how_to_use'],
                'partner_valid_until' => $item['partner_valid_until'],   // YYYY-MM-DD or null
                'quantity_left'       => $left,                          // 0 = sold out (or past validity)
            ];
        }
    } else {
        $available = (int) $r['stock'] > 0;
    }
    $out = [
        'id'          => (int) $r['id'],
        'status'      => 'live',
        'reward_type' => $type,
        'title'       => $r['title'],
        'value_label' => $r['value_label'],
        'description' => $r['description'],
        'points_cost' => $cost,
        'terms'       => $r['terms'],
        'image'       => rwd_file_url(REWARD_IMG_FOLDER, $r['image']),
        'available'   => $available,
        'voucher'     => $voucher,      // direct rewards only (null for mystery: revealed after redeeming)
        'points_needed' => null,
    ];
    if ($balance !== null) {
        $out['points_needed'] = max(0, $cost - $balance);
        $out['can_redeem'] = $available && $balance >= $cost;
    }
    return $out;
}

function rwd_rewards_response($db, ?int $memberId): void
{
    $today = rwd_now()->format('Y-m-d');
    $rows = rwd_list($db, $today);
    if ($rows === null) rwd_unavailable();
    $balance = null;
    if ($memberId !== null) {
        $balance = kla_points_balance($db, $memberId);
        if ($balance === null) rwd_unavailable();
    }
    $directIds = [];
    foreach ($rows as $r) if ($r['status'] === 'live' && rwd_reward_type($r) === 'direct') $directIds[] = (int) $r['id'];
    $direct = rwd_direct_items($db, $directIds);
    if ($direct === null) rwd_unavailable();
    $out = ['ok' => true];
    if ($memberId !== null) $out['balance'] = $balance;
    $out += [
        'rewards'      => array_map(fn($r) => rwd_reward_out($r, $balance, $direct[(int) $r['id']] ?? null, $today), $rows),
        'office'       => rwd_office($db),
        'terms'        => rwd_general_terms($db),
        'collect_days' => CLAIM_COLLECT_DAYS,
    ];
    klb_json($out);
}

// One claim with its voucher, for the app. $row = rwd_claims() row.
function rwd_claim_out(array $c, string $today): array
{
    $daysLeft = null;
    if ($c['status'] === 'reserved') {
        $daysLeft = max(0, (int) (new DateTimeImmutable($today, rwd_tz()))->diff(new DateTimeImmutable($c['collect_by'], rwd_tz()))->format('%r%a'));
    }
    return [
        'id'           => (int) $c['id'],
        'claim_code'   => $c['claim_code'],
        'status'       => $c['status'],
        'reward'       => ['id' => (int) $c['reward_id'], 'title' => $c['reward_title'], 'value_label' => $c['value_label']],
        'voucher'      => [
            'partner_name'        => $c['partner_name'],
            'partner_logo'        => rwd_file_url(REWARD_LOGO_FOLDER, $c['partner_logo']),
            'category'            => $c['category'],
            'title'               => $c['voucher_title'],
            'value'               => $c['voucher_value'],
            'how_to_use'          => $c['how_to_use'],
            'partner_valid_until' => $c['partner_valid_until'],   // YYYY-MM-DD or null
        ],
        'points_spent' => (int) $c['points_spent'],
        'redeemed_at'  => kla_points_iso($c['redeemed_at']),
        'collect_by'   => $c['collect_by'],                       // YYYY-MM-DD, last day to collect
        'days_left'    => $daysLeft,                              // reserved only
        'collected_at' => kla_points_iso($c['collected_at']),
    ];
}

// Claims joined with their voucher and reward. $where uses the alias d (app_redemptions).
function rwd_claims($db, string $where, string $types, array $params, string $tail = 'ORDER BY d.id DESC'): ?array
{
    return rwd_rows($db, "SELECT d.*, r.title AS reward_title, r.value_label,
                                 i.partner_name, i.partner_logo, i.category, i.voucher_title, i.voucher_value,
                                 i.how_to_use, i.partner_valid_until
                            FROM app_redemptions d
                            JOIN app_rewards r      ON r.id = d.reward_id
                            JOIN app_reward_items i ON i.id = d.item_id
                           WHERE $where $tail", $types, $params);
}

/**
 * Close a reserved claim: 'expired' or 'cancelled'. Optionally refunds the points and puts the
 * voucher back in its pool. One transaction; only a claim that is still 'reserved' changes.
 * Returns true if this call closed it.
 */
function rwd_close_claim($db, int $id, string $to, bool $refund, bool $restock): bool
{
    if (!in_array($to, ['expired', 'cancelled'], true)) return false;
    if (!rwd_begin($db)) return false;
    $rows = rwd_rows($db, 'SELECT id, member_id, item_id, points_spent, status FROM app_redemptions WHERE id = ? FOR UPDATE', 'i', [$id]);
    if (!$rows || $rows[0]['status'] !== 'reserved') {
        rwd_rollback($db);
        return false;
    }
    $c = $rows[0];
    $nowSql = kla_points_now_sql();
    [$ok] = rwd_exec($db, "UPDATE app_redemptions SET status = ? WHERE id = ? AND status = 'reserved'", 'si', [$to, $id]);
    if ($ok && $restock) {
        [$ok, , $back] = rwd_exec($db, 'UPDATE app_reward_items SET quantity_left = quantity_left + 1, updated_at = ?
                                        WHERE id = ? AND quantity_left < quantity_total', 'si', [$nowSql, (int) $c['item_id']]);
        // Remember that the voucher is back in the pool: such a claim can't be extended / re-opened later.
        if ($ok && $back === 1 && rwd_extensions_ready($db)) {
            [$ok] = rwd_exec($db, 'UPDATE app_redemptions SET restocked_at = ? WHERE id = ?', 'si', [$nowSql, $id]);
        }
    }
    // A refund can only ever be given once per claim: the claim must still be 'reserved' (locked above), and
    // app_points has UNIQUE (member_id, source, source_ref) = (member, 'reward_refund', claim id). A duplicate
    // makes kla_award_points return false, which rolls this whole close back.
    if ($ok && $refund && (int) $c['points_spent'] > 0) {
        $ok = kla_award_points($db, (int) $c['member_id'], 'reward_refund', (string) $id, (int) $c['points_spent']);
    }
    if (!$ok || !mysqli_commit($db)) {
        error_log('[rewards] close claim ' . $id . ' as ' . $to . ' failed');
        rwd_rollback($db);
        return false;
    }
    mysqli_autocommit($db, true);
    return true;
}

// Migration 012 ran: app_redemptions.restocked_at + app_redemption_extensions exist.
function rwd_extensions_ready($db): bool
{
    static $ok = null;
    if ($ok !== null) return $ok;
    $a = @mysqli_query($db, "SHOW COLUMNS FROM app_redemptions LIKE 'restocked_at'");
    $b = @mysqli_query($db, "SHOW TABLES LIKE 'app_redemption_extensions'");
    return $ok = ($a && mysqli_num_rows($a) === 1 && $b && mysqli_num_rows($b) === 1);
}

// Latest allowed new collect_by for a claim: CLAIM_EXTEND_MAX_DAYS after max(current collect_by, today).
function rwd_extend_max_date(string $collectBy, string $today): string
{
    $base = max($collectBy, $today);   // YYYY-MM-DD strings compare correctly
    return (new DateTimeImmutable($base, rwd_tz()))->modify('+' . CLAIM_EXTEND_MAX_DAYS . ' days')->format('Y-m-d');
}

/**
 * Staff: move a claim's collect_by to $newDate (reason required). Allowed for 'reserved' claims, and for
 * 'expired' claims whose voucher was NOT put back into the pool and whose points were NOT refunded
 * (the claim is re-opened as 'reserved'). Logged in app_redemption_extensions (admin, time, old/new date).
 * Returns [bool ok, string message].
 */
function rwd_extend_claim($db, int $id, string $newDate, string $reason, string $admin, string $today): array
{
    if (!rwd_extensions_ready($db)) return [false, 'Extending needs migrations/012_app_reward_extensions.sql. Run it first.'];
    $d = DateTimeImmutable::createFromFormat('!Y-m-d', $newDate, rwd_tz());
    if (!$d || $d->format('Y-m-d') !== $newDate) return [false, 'Choose a valid new date.'];
    $reason = trim(preg_replace('/\s+/', ' ', $reason));
    if (mb_strlen($reason) < 3) return [false, 'Enter a reason for the extension.'];
    $reason = mb_substr($reason, 0, 255);
    $admin = mb_substr($admin !== '' ? $admin : 'admin', 0, 100);

    if (!rwd_begin($db)) return [false, 'Could not extend the claim. Please try again.'];
    $rows = rwd_rows($db, 'SELECT id, member_id, claim_code, status, collect_by, restocked_at FROM app_redemptions WHERE id = ? FOR UPDATE', 'i', [$id]);
    $fail = function (string $msg) use ($db) {
        rwd_rollback($db);
        return [false, $msg];
    };
    if (!$rows) return $fail('That claim no longer exists.');
    $c = $rows[0];
    $code = $c['claim_code'];
    if ($c['status'] === 'collected' || $c['status'] === 'cancelled') {
        return $fail('Claim ' . $code . ' is ' . $c['status'] . ' and can\'t be extended.');
    }
    if ($c['status'] === 'expired') {
        if ($c['restocked_at'] !== null) {
            return $fail('Claim ' . $code . ' can\'t be extended: its voucher already went back into the pool when the claim expired. '
                . 'The member would need to redeem again (or cancel this claim to refund the points).');
        }
        $refunded = rwd_rows($db, "SELECT id FROM app_points WHERE member_id = ? AND source = 'reward_refund' AND source_ref = ?",
            'is', [(int) $c['member_id'], (string) $id]);
        if ($refunded === null) return $fail('Could not extend the claim. Please try again.');
        if ($refunded) return $fail('Claim ' . $code . ' can\'t be extended: its points were already refunded when it expired.');
    }
    $max = rwd_extend_max_date($c['collect_by'], $today);
    if ($newDate <= $c['collect_by']) return $fail('The new date must be after the current deadline (' . $c['collect_by'] . ').');
    if ($newDate < $today) return $fail('The new date can\'t be in the past.');
    if ($newDate > $max) return $fail('The new date can be at most ' . CLAIM_EXTEND_MAX_DAYS . ' days later: ' . $max . ' or earlier.');

    $nowSql = rwd_now()->format('Y-m-d H:i:s');
    [$ok, , $n] = rwd_exec($db, "UPDATE app_redemptions SET collect_by = ?, status = 'reserved' WHERE id = ? AND status = ?",
        'sis', [$newDate, $id, $c['status']]);
    if ($ok && $n === 1) {
        [$ok] = rwd_exec($db, 'INSERT INTO app_redemption_extensions (redemption_id, old_collect_by, new_collect_by, old_status, reason, admin, created_at)
                               VALUES (?, ?, ?, ?, ?, ?, ?)', 'issssss', [$id, $c['collect_by'], $newDate, $c['status'], $reason, $admin, $nowSql]);
    }
    if (!$ok || $n !== 1 || !mysqli_commit($db)) {
        error_log('[rewards] extend claim ' . $id . ' failed');
        return $fail('Could not extend the claim. Please try again.');
    }
    mysqli_autocommit($db, true);
    return [true, 'Claim ' . $code . ($c['status'] === 'expired' ? ' re-opened and' : '') . ' extended: collect by ' . $newDate . ' (was ' . $c['collect_by'] . ').'];
}

// Reserved claims whose collect_by is before $today become 'expired'. $memberId = null for everyone.
// Returns how many were expired (by this call).
function rwd_expire_due($db, string $today, ?int $memberId = null): int
{
    $rows = $memberId === null
        ? rwd_rows($db, "SELECT id FROM app_redemptions WHERE status = 'reserved' AND collect_by < ? ORDER BY id LIMIT 500", 's', [$today])
        : rwd_rows($db, "SELECT id FROM app_redemptions WHERE status = 'reserved' AND collect_by < ? AND member_id = ?", 'si', [$today, $memberId]);
    $n = 0;
    foreach ($rows ?? [] as $r) {
        if (rwd_close_claim($db, (int) $r['id'], 'expired', CLAIM_EXPIRED_REFUND, CLAIM_EXPIRED_RESTOCK)) $n++;
    }
    return $n;
}

// Ends the request with an existing claim (a repeated redeem: double tap / same request_id).
function rwd_send_existing($db, int $memberId, int $redemptionId, string $today): void
{
    $rows = rwd_claims($db, 'd.id = ? AND d.member_id = ?', 'ii', [$redemptionId, $memberId]);
    if (!$rows) rwd_unavailable();
    $claim = rwd_claim_out($rows[0], $today);
    klb_json([
        'ok'           => true,
        'repeated'     => true,
        'claim'        => $claim,
        'points_spent' => $claim['points_spent'],
        'balance'      => kla_points_balance($db, $memberId),
    ]);
}


// --- Rewards for guests ---------------------------------------------------------------
if (isset($_POST['appRewardsPublic'])) {
    kla_boot();
    rwd_rewards_response($db, null);
}


// --- Rewards with this member's points ---------------------------------------------------
if (isset($_POST['appRewards'])) {
    kla_boot();
    $member = kla_require_member($db);
    rwd_rewards_response($db, (int) $member['id']);
}


// --- Redeem a reward --------------------------------------------------------------------
if (isset($_POST['appRedeemReward'])) {
    kla_boot();
    $member = kla_require_member($db);
    $memberId = (int) $member['id'];
    $now = rwd_now();
    $nowSql = $now->format('Y-m-d H:i:s');
    $today = $now->format('Y-m-d');

    $rewardId = filter_var($_POST['reward_id'] ?? null, FILTER_VALIDATE_INT);
    if ($rewardId === false || $rewardId <= 0) rwd_fail('invalid', 'Invalid request.', 400);
    $requestId = trim((string) ($_POST['request_id'] ?? ''));
    if ($requestId !== '' && !preg_match('/^[A-Za-z0-9_-]{8,64}$/', $requestId)) rwd_fail('invalid', 'Invalid request.', 400);
    if ((string) ($_POST['agreed_terms'] ?? '') !== '1') {
        rwd_fail('terms_not_agreed', 'Please agree to the Terms & Conditions to redeem this reward.', 422);
    }

    // A repeat of a redeem that already went through: same claim back, nothing charged.
    if ($requestId !== '') {
        $prev = rwd_rows($db, 'SELECT id FROM app_redemptions WHERE member_id = ? AND request_id = ?', 'is', [$memberId, $requestId]);
        if ($prev === null) rwd_unavailable();
        if ($prev) rwd_send_existing($db, $memberId, (int) $prev[0]['id'], $today);
    }

    $rows = rwd_rows($db, 'SELECT * FROM app_rewards WHERE id = ?', 'i', [$rewardId]);   // * : reward_type only after migration 013
    if ($rows === null) rwd_unavailable();
    if (!$rows || $rows[0]['status'] === 'teaser') rwd_fail('not_found', 'This reward is not available.', 404);
    if ($rows[0]['status'] !== 'live') rwd_fail('closed', 'This reward is closed.', 422);
    $cost = (int) $rows[0]['points_cost'];
    if ($cost < 1) rwd_fail('not_found', 'This reward is not available.', 404);
    $direct = rwd_reward_type($rows[0]) === 'direct';

    // One redeem per member at a time: lock the member row. Everything below commits together or not at all.
    if (!rwd_begin($db)) rwd_unavailable();
    $lock = rwd_rows($db, 'SELECT id FROM members WHERE id = ? FOR UPDATE', 'i', [$memberId]);
    if (!$lock) {
        rwd_rollback($db);
        rwd_unavailable();
    }

    // Double tap: the other request (same request_id, or same reward moments ago) has just finished.
    $since = $now->modify('-' . REWARD_REPEAT_WINDOW_S . ' seconds')->format('Y-m-d H:i:s');
    $prev = $requestId !== ''
        ? rwd_rows($db, 'SELECT id FROM app_redemptions WHERE member_id = ? AND request_id = ?', 'is', [$memberId, $requestId])
        : rwd_rows($db, 'SELECT id FROM app_redemptions WHERE member_id = ? AND reward_id = ? AND redeemed_at >= ? ORDER BY id DESC LIMIT 1',
            'iis', [$memberId, $rewardId, $since]);
    if ($prev === null) {
        rwd_rollback($db);
        rwd_unavailable();
    }
    if ($prev) {
        rwd_rollback($db);
        rwd_send_existing($db, $memberId, (int) $prev[0]['id'], $today);
    }

    // Pool: lock every item that still has stock, so two members can't take the last one.
    // Direct: always its one voucher, the first active item (the same one appRewards shows), locked.
    $items = $direct
        ? rwd_rows($db, 'SELECT id, quantity_left, partner_valid_until FROM app_reward_items
                          WHERE reward_id = ? AND is_active = 1 ORDER BY id LIMIT 1 FOR UPDATE', 'i', [$rewardId])
        : rwd_rows($db, 'SELECT id, quantity_left FROM app_reward_items
                          WHERE reward_id = ? AND is_active = 1 AND quantity_left > 0
                            AND (partner_valid_until IS NULL OR partner_valid_until >= ?)
                          ORDER BY id FOR UPDATE', 'is', [$rewardId, $today]);
    if ($items === null) {
        rwd_rollback($db);
        rwd_unavailable();
    }
    if ($direct && $items && rwd_item_left($items[0], $today) < 1) $items = [];
    if (!$items) {
        rwd_rollback($db);
        rwd_fail('sold_out', $direct ? 'This voucher has been fully claimed — more coming soon'
                                     : 'All mystery vouchers have been claimed — more coming soon', 422);
    }

    $balance = kla_points_balance($db, $memberId);
    if ($balance === null) {
        rwd_rollback($db);
        rwd_unavailable();
    }
    if ($balance < $cost) {
        rwd_rollback($db);
        rwd_fail('not_enough_points', 'You need ' . ($cost - $balance) . ' more points to redeem this reward.', 422,
            ['points_needed' => $cost - $balance, 'balance' => $balance, 'points_cost' => $cost]);
    }

    // Random voucher, weighted by how many of each are left (a direct reward has exactly one item here).
    $total = 0;
    foreach ($items as $it) $total += (int) $it['quantity_left'];
    $pick = random_int(1, $total);
    $itemId = (int) $items[0]['id'];
    foreach ($items as $it) {
        $pick -= (int) $it['quantity_left'];
        if ($pick <= 0) {
            $itemId = (int) $it['id'];
            break;
        }
    }

    $fail = function (string $what) use ($db, $memberId, $rewardId) {
        error_log('[rewards] redeem failed (' . $what . '): member ' . $memberId . ' reward ' . $rewardId);
        rwd_rollback($db);
        rwd_unavailable();
    };

    [$ok, , $affected] = rwd_exec($db, 'UPDATE app_reward_items SET quantity_left = quantity_left - 1, updated_at = ?
                                         WHERE id = ? AND quantity_left > 0', 'si', [$nowSql, $itemId]);
    if (!$ok || $affected !== 1) $fail('stock');

    $collectBy = $now->modify('+' . CLAIM_COLLECT_DAYS . ' days')->format('Y-m-d');
    $reqId = $requestId !== '' ? $requestId : null;
    $redemptionId = 0;
    for ($try = 0; $try < 5 && $redemptionId === 0; $try++) {
        [$ok, $errno, , $insertId] = rwd_exec($db,
            "INSERT INTO app_redemptions (member_id, reward_id, item_id, points_spent, claim_code, request_id, status,
                                          collect_by, redeemed_at, agreed_terms_at)
             VALUES (?, ?, ?, ?, ?, ?, 'reserved', ?, ?, ?)",
            'iiiisssss', [$memberId, $rewardId, $itemId, $cost, rwd_claim_code(), $reqId, $collectBy, $nowSql, $nowSql]);
        if ($ok) $redemptionId = $insertId;
        elseif ($errno !== 1062) break;   // 1062 = claim code taken (request_id can't clash: the member row is locked)
    }
    if ($redemptionId <= 0) $fail('insert');

    if (!kla_award_points($db, $memberId, 'reward_redeem', (string) $redemptionId, -$cost)) $fail('points');
    if (!mysqli_commit($db)) $fail('commit');
    mysqli_autocommit($db, true);

    $rows = rwd_claims($db, 'd.id = ?', 'i', [$redemptionId]);
    if (!$rows) rwd_unavailable();   // committed; it shows in appMyVouchers
    klb_json([
        'ok'           => true,
        'repeated'     => false,
        'claim'        => rwd_claim_out($rows[0], $today),
        'points_spent' => $cost,
        'balance'      => kla_points_balance($db, $memberId),
    ]);
}


// --- This member's vouchers (newest first) ---------------------------------------------
if (isset($_POST['appMyVouchers'])) {
    kla_boot();
    $member = kla_require_member($db);
    $memberId = (int) $member['id'];
    header('Cache-Control: no-store');
    $today = rwd_now()->format('Y-m-d');

    rwd_expire_due($db, $today, $memberId);
    $rows = rwd_claims($db, 'd.member_id = ?', 'i', [$memberId], 'ORDER BY d.redeemed_at DESC, d.id DESC LIMIT 200');
    if ($rows === null) rwd_unavailable();
    $claims = array_map(fn($c) => rwd_claim_out($c, $today), $rows);
    klb_json([
        'ok'           => true,
        'vouchers'     => $claims,
        'reserved'     => count(array_filter($claims, fn($c) => $c['status'] === 'reserved')),
        'office'       => rwd_office($db),
        'collect_days' => CLAIM_COLLECT_DAYS,
    ]);
}




