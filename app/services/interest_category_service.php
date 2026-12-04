<?php
declare(strict_types=1);

require_once __DIR__ . '/../core/direct_access_guard.php';

// Groups free-text interest names and tags into broad categories for the
// "Discover new interests" grid on discover.php.
//
// Interests and tags are typed by users, so a category is decided by keywords:
// an interest card belongs to a category when its interest name or one of its
// tags contains one of that category's keywords as a whole word or phrase
// (case and punctuation are ignored, and a trailing "s" is allowed, so
// "Music and Arts" matches "art" and "Startups" matches "startup").
// A card can belong to more than one category, e.g. "Coffee Business".
//
// To place a new kind of tag, add a keyword to the category that fits best.
const INTEREST_CATEGORIES = [
    'art' => [
        'label' => 'Art & Design',
        'examples' => 'Music, drawing, photography',
        'keywords' => [
            'art', 'artist', 'music', 'musician', 'song', 'singing', 'guitar', 'piano',
            'drawing', 'painting', 'illustration', 'sketching', 'design', 'graphic design',
            'ux', 'ui', 'photography', 'film', 'filmmaking', 'video', 'animation', 'writing',
            'poetry', 'fashion', 'dance', 'theater', 'theatre', 'sculpture', 'craft',
            'creative', 'game design', 'podcast', 'audio',
            'journalism', 'storytelling', 'architecture',
        ],
    ],
    'tech' => [
        'label' => 'Tech & Science',
        'examples' => 'AI, web development, open source',
        'keywords' => [
            'tech', 'technology', 'ai', 'artificial intelligence', 'machine learning',
            'deep learning', 'computer vision', 'data', 'data science', 'software',
            'web development', 'web dev', 'app', 'mobile', 'coding', 'programming',
            'open source', 'hackathon', 'robotics', 'cybersecurity', 'blockchain', 'cloud',
            'gaming', 'game development', 'computer science', 'engineering', 'hardware',
            'science', 'research', 'physics', 'chemistry', 'math', 'vr', 'ar',
            '3d printing', 'iot', 'drone', 'space', 'aerospace', 'astronomy', 'arduino',
            'devops', 'web3', 'crypto', 'stem',
        ],
    ],
    'business' => [
        'label' => 'Business',
        'examples' => 'Startups, fintech, e-commerce',
        'keywords' => [
            'business', 'startup', 'entrepreneurship', 'entrepreneur', 'founder', 'fintech',
            'finance', 'payment', 'banking', 'open banking', 'investing', 'e commerce',
            'ecommerce', 'marketing', 'sales', 'product management', 'retail',
            'real estate', 'consulting', 'economics',
        ],
    ],
    'education' => [
        'label' => 'Education',
        'examples' => 'Edtech, tutoring, mentoring',
        'keywords' => [
            'education', 'edtech', 'teaching', 'tutoring', 'mentoring', 'study',
            'school', 'university', 'student', 'online learning', 'career', 'internship', 'debate',
        ],
    ],
    'health' => [
        'label' => 'Health & Lifestyle',
        'examples' => 'Fitness, sports, travel',
        'keywords' => [
            'health', 'healthcare', 'medicine', 'medical', 'mental health', 'wellness',
            'fitness', 'sport', 'gym', 'running', 'yoga', 'nutrition', 'biology',
            'biotech', 'neuroscience', 'food', 'cooking', 'coffee', 'travel', 'outdoors',
            'hiking', 'lifestyle', 'psychology', 'nursing', 'cycling',
        ],
    ],
    'impact' => [
        'label' => 'Social Impact',
        'examples' => 'Climate, sustainability, nonprofits',
        'keywords' => [
            'social impact', 'impact', 'climate', 'sustainability', 'environment',
            'nonprofit', 'non profit', 'community', 'volunteering', 'volunteer',
            'financial inclusion', 'equity', 'accessibility', 'policy', 'civic', 'agriculture',
            'gardening', 'urban planning', 'animal', 'housing', 'law',
            'social good', 'renewable energy', 'clean energy',
        ],
    ],
];

/**
 * Lowercase a phrase and turn punctuation into spaces ("E-commerce" -> "e commerce").
 */
function interest_category_normalize(string $value): string
{
    $normalized = preg_replace('/[^\p{L}\p{N}]+/u', ' ', $value) ?? $value;
    $normalized = trim(preg_replace('/\s+/u', ' ', $normalized) ?? $normalized);

    return function_exists('mb_strtolower') ? mb_strtolower($normalized) : strtolower($normalized);
}

/**
 * Return the category keys whose keywords appear in $text.
 *
 * @return string[]
 */
function interest_categories_for_text(string $text): array
{
    $normalized = interest_category_normalize($text);
    if ($normalized === '') {
        return [];
    }

    $padded = ' ' . $normalized . ' ';
    $matches = [];

    foreach (INTEREST_CATEGORIES as $key => $category) {
        foreach ($category['keywords'] as $keyword) {
            $keyword = interest_category_normalize($keyword);
            if (
                str_contains($padded, ' ' . $keyword . ' ')
                || str_contains($padded, ' ' . $keyword . 's ')
                || str_contains($padded, ' ' . $keyword . 'es ')
            ) {
                $matches[] = $key;
                break;
            }
        }
    }

    return $matches;
}

/**
 * Map each category to the interest names and tags on these cards that fall into it.
 *
 * @param array<int, array<string, mixed>> $interestCards From find_profile_interest_cards().
 * @return array<string, string[]> Category key => matched labels, in card order.
 */
function interest_categories_for_cards(array $interestCards): array
{
    $categories = [];

    foreach ($interestCards as $card) {
        $labels = [(string) ($card['interest'] ?? '')];
        foreach (($card['tags'] ?? []) as $tag) {
            if (is_string($tag)) {
                $labels[] = $tag;
            }
        }

        foreach ($labels as $label) {
            $label = trim($label);
            foreach (interest_categories_for_text($label) as $key) {
                $categories[$key][interest_category_normalize($label)] = $label;
            }
        }
    }

    return array_map('array_values', $categories);
}

function is_interest_category(?string $key): bool
{
    return is_string($key) && array_key_exists($key, INTEREST_CATEGORIES);
}
