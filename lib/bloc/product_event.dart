abstract class ProductEvent {}

// Call once at the start to load page 1
class LoadProducts extends ProductEvent {}

// Call when user scrolls to the bottom to load the next page
class LoadMoreProducts extends ProductEvent {}
