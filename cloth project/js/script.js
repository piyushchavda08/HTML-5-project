// Alpha Lauren - Global Scriptex

document.addEventListener('DOMContentLoaded', () => {
  // Initialize AOS (Animate on Scroll)
  if (typeof AOS !== 'undefined') {
    AOS.init({
      once: true,
      duration: 800,
      offset: 100,
    });
  }

  // Navbar background change on scroll
  const navbar = document.querySelector('.navbar');
  if (navbar) {
    window.addEventListener('scroll', () => {
      if (window.scrollY > 50) {
        navbar.classList.add('scrolled');
      } else {
        navbar.classList.remove('scrolled');
      }
    });
  }

  // Simple cart logic mockup
  const cartBadges = document.querySelectorAll('.cart-badge');
  const addToCartBtns = document.querySelectorAll('.add-to-cart-btn');

  let cartCount = parseInt(localStorage.getItem('cartCount')) || 0;
  updateCartBadge();

  addToCartBtns.forEach(btn => {
    btn.addEventListener('click', (e) => {
      e.preventDefault();
      cartCount++;
      localStorage.setItem('cartCount', cartCount);
      updateCartBadge();
      
      // Simple feedback animation
      const originalText = btn.innerHTML;
      btn.innerHTML = '<i class="fas fa-check"></i> Added';
      btn.classList.add('btn-success');
      btn.classList.remove('btn-primary-custom');
      
      setTimeout(() => {
        btn.innerHTML = originalText;
        btn.classList.remove('btn-success');
        btn.classList.add('btn-primary-custom');
      }, 2000);
    });
  });

  function updateCartBadge() {
    cartBadges.forEach(badge => {
      badge.textContent = cartCount;
      if (cartCount > 0) {
        badge.style.display = 'inline-block';
      } else {
        badge.style.display = 'none';
      }
    });
  }
});
