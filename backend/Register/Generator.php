<?php

$adjectives = ['happy', 'crazy', 'awesome', 'fearless', 'cool', 'brave', 'mysterious', 'fantastic', 'victorious', 'sneaky', 'mighty', 'epic', 'furious', 'swift', 'glorious', 'daring', 'jolly', 'dazzling', 'dynamic', 'fierce', 'fierce', 'lucky', 'gallant', 'brawny', 'charming', 'dashing', 'enthusiastic', 'graceful', 'vigilant', 'powerful', 'magnificent', 'valiant', 'witty', 'ambitious', 'cunning', 'frosty', 'bouncy', 'zesty', 'plucky', 'stellar', 'radiant', 'vivacious', 'tenacious', 'snazzy', 'courageous', 'dapper'];

$nouns = ['wolf', 'tiger', 'lion', 'dragon', 'eagle', 'hawk', 'phoenix', 'panther', 'jaguar', 'falcon', 'warrior', 'ninja', 'storm', 'blade', 'saber', 'thunder', 'flame', 'shadow', 'tornado', 'rider', 'hero', 'wizard', 'warlock', 'champion', 'phantom', 'sorcerer', 'samurai', 'savage', 'wrangler', 'prowler', 'guardian', 'viper', 'stallion', 'gladiator', 'crusader', 'swashbuckler', 'marauder', 'enigma', 'bruiser', 'gadget', 'monarch', 'clutch', 'cosmic', 'glimmer', 'trapper', 'whirlwind', 'chancellor', 'blitz', 'whiz'];

function getRandomElement($array) {
    $randomIndex = array_rand($array);
    return $array[$randomIndex];
}

function getRandomNumber() {
    return rand(1, 999);
}

function generateNickname() {
    global $adjectives, $nouns;
    $randomAdjective = getRandomElement($adjectives);
    $randomNoun = getRandomElement($nouns);
    $randomNumber = getRandomNumber();
    return $randomAdjective . '_' . $randomNoun.$randomNumber;
}
echo generateNickname();

?>
