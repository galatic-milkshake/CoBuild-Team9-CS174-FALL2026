<?php
declare(strict_types=1);

require_once __DIR__ . '/../app/services/interest_category_service.php';

function check_category(bool $condition, string $description): void
{
    if (!$condition) {
        throw new RuntimeException($description);
    }
}

$expectations = [
    'Music and Arts' => ['art'],
    'drawing' => ['art'],
    'Artificial Intelligence' => ['tech'],
    'machine learning' => ['tech'],
    'AI Agent' => ['tech'],
    'Cal Hackathon' => ['tech'],
    'Open Source' => ['tech'],
    'Fintech' => ['business'],
    'Startups' => ['business'],
    'E-commerce' => ['business'],
    'Coffee Business' => ['business', 'health'],
    'Education' => ['education'],
    'edtech' => ['education'],
    'Sports and Fitness' => ['health'],
    'Healthcare' => ['health'],
    'Travel' => ['health'],
    'Climate and Sustainability' => ['impact'],
    'Social Impact' => ['impact'],
    'financial inclusion' => ['impact'],
    'Party' => [],
    '' => [],
];

foreach ($expectations as $text => $expected) {
    $actual = interest_categories_for_text($text);
    sort($actual);
    sort($expected);
    check_category($actual === $expected, sprintf(
        '"%s" should be in [%s], got [%s].',
        $text,
        implode(', ', $expected),
        implode(', ', $actual)
    ));
}

// Whole words only: "start" is not "startup", and "art" is not inside "smart".
check_category(interest_categories_for_text('smart contracts') === [], '"smart" must not match "art".');

$cards = [
    ['interest' => 'Coffee Business', 'tags' => ['latte art', 'san jose']],
    ['interest' => 'Fintech', 'tags' => ['payments', 'Startups']],
];
$byCategory = interest_categories_for_cards($cards);
check_category($byCategory['business'] === ['Coffee Business', 'Fintech', 'payments', 'Startups'], 'Business labels are collected in card order.');
check_category($byCategory['art'] === ['latte art'], 'A tag can place a card in another category.');
check_category($byCategory['health'] === ['Coffee Business'], 'Coffee counts as lifestyle.');
check_category(!isset($byCategory['education']), 'Unrelated categories are left out.');

echo "Interest category tests passed.\n";
