/// How the library draws what it holds.
///
/// A grid answers "what is on my shelf" at a glance; a list answers "how far through am I",
/// because it has room beside each cover for the progress a card can only caption.
enum LibraryView {
  grid,
  list;

  /// The other one, which is what the toggle switches to and what its icon shows.
  LibraryView get other => this == grid ? list : grid;
}
