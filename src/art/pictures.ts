/** Which photo shows each picture id. Anything not listed here is drawn in drawings.tsx. */
const same = ['lion', 'lion-resting', 'lion-mouth', 'lion-paw', 'lions-gentle', 'many-lions', 'duck', 'duck-swimming', 'yellow-duckling', 'elephant', 'elephant-drinking', 'elephant-trunk', 'elephant-foot', 'ladybug', 'ladybug-flying', 'gentle-pat', 'penguin', 'one-penguin', 'two-penguins', 'penguin-beak', 'penguin-feet', 'penguin-swimming', 'penguins-walking', 'fish', 'fish-in-anemone', 'frog', 'frog-eyes', 'frog-jumping', 'frog-on-leaf', 'turtle', 'turtle-in-shell', 'turtle-swimming', 'pig', 'pig-in-mud', 'pig-ears', 'pig-nose',
  'cow', 'cow-eating', 'pig-eating', 'shark', 'shark-swimming', 'shark-teeth', 'whale', 'whale-spout', 'whale-tail', 'blue-sea', 'gorilla', 'gorilla-rest', 'gorilla-baby', 'gorilla-hands', 'same-gorillas', 'gorilla-and-parrot', 'parrot', 'parrot-blue', 'chicken', 'chicken-pecking', 'chicken-legs', 'rabbit', 'rabbit-b', 'rabbit-burrow', 'mouse', 'mouse-b']
export const PHOTOS: Record<string, string> = {
  ...Object.fromEntries(same.map(id => [id, id])),
  'one-lion': 'lion', 'big-elephant': 'elephant', 'small-duck': 'duck', 'red-ladybug': 'ladybug', 'orange-fish': 'fish', 'green-frog': 'frog', 'small-frog': 'frog-on-leaf',
}
export const photoUrl = (id: string) => `/photos/${PHOTOS[id]}.webp`
