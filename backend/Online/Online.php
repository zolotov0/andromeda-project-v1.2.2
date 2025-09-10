<?php
    $data = $_GET['data'] ?? "not found";
    require_once('../Features.php');

    if ($data != "not found") {
        try {
            $decryptedText = $featuresClass->decryptText($data, $featuresClass->key, $featuresClass->iv);
            $data = json_decode($decryptedText, true);
            if ($data === null && json_last_error() !== JSON_ERROR_NONE) {
                echo "Error";
                exit();
            }
        } catch (Exception $e) {
            echo "Error";
            exit();
        }
    }

    $users_in_session = json_decode(file_get_contents('users.json'), true);

    $server_time = time();
    if (!$featuresClass->isJson($data['TOKEN'])) {
        $token = isset($data['VERSION']) ? $data['VERSION'] : "Not Defined";
        $users_in_session[$data['TOKEN']] = [
            $server_time + 50,
            $token
        ];
    }

    $keys_to_remove = array();
    foreach ($users_in_session as $key => $value) {
        if ($value[0] < $server_time)
            $keys_to_remove[] = $key;
    }

    foreach ($keys_to_remove as $key)
        unset($users_in_session[$key]);

    file_put_contents('users.json', json_encode($users_in_session));

    echo count($users_in_session);
?>
