const header = document.getElementById('site-header');
const navToggle = document.getElementById('nav-toggle');
const navList = document.getElementById('nav-list');

function syncHeaderScroll() {
  if (!header) return;
  header.classList.toggle('is-scrolled', window.scrollY > 24);
}

window.addEventListener('scroll', syncHeaderScroll, { passive: true });
syncHeaderScroll();

if (navToggle && navList) {
  navToggle.addEventListener('click', () => {
    const isOpen = navList.classList.toggle('is-open');
    navToggle.setAttribute('aria-expanded', String(isOpen));
  });

  navList.querySelectorAll('a').forEach((link) => {
    link.addEventListener('click', () => {
      navList.classList.remove('is-open');
      navToggle.setAttribute('aria-expanded', 'false');
    });
  });
}

const tabs = Array.from(document.querySelectorAll('[role="tab"]'));
const panels = Array.from(document.querySelectorAll('[role="tabpanel"]'));

function activateTab(selectedTab) {
  const targetId = selectedTab.getAttribute('aria-controls');
  tabs.forEach((tab) => {
    tab.setAttribute('aria-selected', String(tab === selectedTab));
  });
  panels.forEach((panel) => {
    panel.hidden = panel.id !== targetId;
  });
}

tabs.forEach((tab) => {
  tab.addEventListener('click', () => activateTab(tab));
});
