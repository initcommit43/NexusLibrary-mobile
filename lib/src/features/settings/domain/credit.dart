/// A service the catalogue comes from, and what is owed for using it.
///
/// Transcribed from the web's `legal/credits.ts`. The wording in [required] is contractual and
/// must not be reworded, shortened or paraphrased — several of these licences say so in as
/// many words.
class Credit {
  const Credit({
    required this.name,
    required this.url,
    required this.use,
    this.required,
  });

  final String name;
  final String url;

  /// What NexusLibrary uses them for, in plain terms.
  final String use;

  /// The attribution the licence demands, verbatim, or null where none is owed.
  final String? required;
}

/// A typeface the app ships, and the licence it ships under.
class FontCredit {
  const FontCredit({required this.name, required this.url, required this.licence});

  final String name;
  final String url;
  final String licence;
}

/// Every service the catalogue is built from, in the order the web lists them.
const List<Credit> nexusCredits = <Credit>[
  Credit(
    name: 'TMDB',
    url: 'https://www.themoviedb.org/',
    use: 'Film and TV metadata, posters and backdrops.',
    // TMDB's API terms require this exact sentence, and their guidance names an about or
    // credits screen as where it belongs.
    required: 'This product uses the TMDB API but is not endorsed or certified by TMDB.',
  ),
  Credit(
    name: 'IGDB',
    url: 'https://www.igdb.com/',
    use: 'Game metadata, cover art and release dates.',
    required: 'Game data provided by IGDB. IGDB is a Twitch company.',
  ),
  Credit(
    name: 'Steam',
    url: 'https://store.steampowered.com/',
    use: 'Your own library, playtimes and achievement progress, when you connect the account.',
    required: 'Powered in part by Steam. Steam and the Steam logo are trademarks of Valve '
        'Corporation. NexusLibrary is not affiliated with or endorsed by Valve.',
  ),
  Credit(
    name: 'AniList',
    url: 'https://anilist.co/',
    use: 'Anime and manga metadata, airing schedules, and your own list when you connect the '
        'account.',
  ),
  Credit(
    name: 'MyAnimeList',
    url: 'https://myanimelist.net/',
    use: 'Your own anime and manga list, when you connect the account.',
    required: 'Data from MyAnimeList. NexusLibrary is not affiliated with MyAnimeList.',
  ),
  Credit(
    name: 'Simkl',
    url: 'https://simkl.com/',
    use: 'Your own film and TV list, when you connect the account.',
  ),
  Credit(
    name: 'Open Library',
    url: 'https://openlibrary.org/',
    use: 'Book metadata and cover images.',
    // Nothing is legally owed — the data is CC0 — and it is credited anyway.
    required: 'Book data from Open Library, an initiative of the Internet Archive.',
  ),
];

const List<FontCredit> nexusFontCredits = <FontCredit>[
  FontCredit(
    name: 'Inter',
    url: 'https://rsms.me/inter/',
    licence: 'SIL Open Font License 1.1',
  ),
  FontCredit(
    name: 'Krub',
    url: 'https://fonts.google.com/specimen/Krub',
    licence: 'SIL Open Font License 1.1',
  ),
];
