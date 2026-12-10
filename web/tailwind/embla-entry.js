import EmblaCarousel from 'embla-carousel';
import Autoplay from 'embla-carousel-autoplay';
import AutoScroll from 'embla-carousel-auto-scroll';

// Expose globally for Hyvä / Alpine.js components
window.EmblaCarousel = EmblaCarousel;
window.EmblaCarouselPlugins = {
    Autoplay,
    AutoScroll
};
