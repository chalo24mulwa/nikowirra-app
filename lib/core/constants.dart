/// Base URL of the shared WIRRA backend (Next.js API routes). NikoWirra has
/// no backend of its own — every request goes to the same production API
/// the website uses. See docs/api-contract.md for the endpoints in use.
const String kApiBaseUrl = 'https://wirra.co.ke';

/// All 47 real Kenyan county names — a client-side copy of the same list the
/// website uses (src/lib/kenya-locations.ts KENYA_COUNTY_NAMES). The backend
/// accepts `county` as a plain string, so no API round-trip is needed to
/// populate this dropdown.
const List<String> kKenyaCounties = [
  'Baringo', 'Bomet', 'Bungoma', 'Busia', 'Elgeyo-Marakwet', 'Embu', 'Garissa',
  'Homa Bay', 'Isiolo', 'Kajiado', 'Kakamega', 'Kericho', 'Kiambu', 'Kilifi',
  'Kirinyaga', 'Kisii', 'Kisumu', 'Kitui', 'Kwale', 'Laikipia', 'Lamu',
  'Machakos', 'Makueni', 'Mandera', 'Marsabit', 'Meru', 'Migori', 'Mombasa',
  "Murang'a", 'Nairobi', 'Nakuru', 'Nandi', 'Narok', 'Nyamira', 'Nyandarua',
  'Nyeri', 'Samburu', 'Siaya', 'Taita-Taveta', 'Tana River', 'Tharaka-Nithi',
  'Trans Nzoia', 'Turkana', 'Uasin Gishu', 'Vihiga', 'Wajir', 'West Pokot',
];
