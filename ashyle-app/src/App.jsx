import React, { useState } from 'react';
import './App.css';

const App = () => {
  const [selectedCategory, setSelectedCategory] = useState('الكل');
  const [searchActive, setSearchActive] = useState(false);
  const [headerOpacity, setHeaderOpacity] = useState(1);
  const [activeTab, setActiveTab] = useState('home');
  const [searchText, setSearchText] = useState('');

  // Handle header opacity optimization
  const handleAppInteraction = (e) => {
    const threshold = window.innerHeight - 150;
    const nextOpacity = e.clientY > threshold ? 0.6 : 1;
    if (headerOpacity !== nextOpacity) {
      setHeaderOpacity(nextOpacity);
    }
  };

  const categories = [
    { name: 'الكل', icon: '▦', color: '#00d4ff' },
    { name: 'ملابس', icon: '👕', color: '#ff00ff' },
    { name: 'عقارات', icon: '🏠', color: '#00ff88' },
    { name: 'سيارات', icon: '🚗', color: '#ffa500' },
    { name: 'هواتف', icon: '📱', color: '#ff8c42' },
    { name: 'أثاث', icon: '🪑', color: '#ff6b42' },
  ];

  const listings = [
    {
      id: 1,
      title: 'Dell Laptop - Core i7',
      price: '320,000 ل.س',
      location: 'دمشق، المزة',
      status: 'new',
      statusText: 'جديد',
      image: '💻',
      category: 'هواتف' // Simulation
    },
    {
      id: 2,
      title: 'فستان سهرة راقي',
      price: '150,000 ل.س',
      location: 'حلب، الشهباء',
      status: 'urgent',
      statusText: 'عاجل',
      image: '👗',
      category: 'ملابس'
    },
    {
      id: 3,
      title: 'سيارة كيا ريو 2022',
      price: '45,000,000 ل.س',
      location: 'حمص، المحطة',
      status: 'new',
      statusText: 'جديد',
      image: '🚗',
      category: 'سيارات'
    },
    {
      id: 4,
      title: 'شقة سكنية 3 وصالة',
      price: '120,000,000 ل.س',
      location: 'اللاذقية، الكورنيش',
      status: 'urgent',
      statusText: 'عاجل',
      image: '🏠',
      category: 'عقارات'
    }
  ];

  // Filtering logic
  const filteredListings = listings.filter((ad) => {
    const matchesCategory = selectedCategory === 'الكل' || ad.category === selectedCategory;
    const matchesSearch = ad.title.toLowerCase().includes(searchText.toLowerCase());
    return matchesCategory && matchesSearch;
  });

  return (
    <div className='ashiyai-app' onMouseMove={handleAppInteraction}>
      {/* HEADER */}
      <header className='ashiyai-header'>
        <div className='logo-section'>
          <span className='logo-icon'>💎</span>
          <h1 className='app-title'>أشيائي</h1>
        </div>
        <button className='menu-btn'>☰</button>
      </header>

      {/* SEARCH SECTION */}
      <section className='search-section'>
        <div className={`search-container ${searchActive ? 'active' : ''}`}>
          <button className='search-add-btn'>+</button>
          <input 
            type='text' 
            placeholder='ابحث عن أشيائك المميزة...' 
            className='search-input'
            value={searchText}
            onChange={(e) => setSearchText(e.target.value)}
            onFocus={() => setSearchActive(true)}
            onBlur={() => setSearchActive(false)}
          />
          <button className='voice-btn'>🎙️</button>
        </div>
      </section>

      {/* CATEGORY SCROLL */}
      <section className='category-scroll' style={{ opacity: headerOpacity }}>
        <div className='categories-container'>
          {categories.map((cat) => (
            <div 
              key={cat.name} 
              className={`category-item-neon ${selectedCategory === cat.name ? 'active' : ''}`}
              style={{ '--cat-color': cat.color }}
              onClick={() => setSelectedCategory(cat.name)}
            >
              <span className='category-icon-neon'>{cat.icon}</span>
              <span className='category-name-neon'>{cat.name}</span>
            </div>
          ))}
        </div>
      </section>

      {/* LISTINGS SECTION */}
      <section className='listings-section'>
        <div className='section-header'>
          <h2>الأحدث</h2>
          <span className='listings-count'>{filteredListings.length} إعلانات</span>
        </div>

        <div className='listings-grid'>
          {filteredListings.map((ad) => (
            <div key={ad.id} className='listing-card'>
              <div className='listing-image-container'>
                <span className={`status-badge ${ad.status}`}>{ad.statusText}</span>
                {ad.image}
              </div>
              <div className='listing-info'>
                <h3 className='listing-title'>{ad.title}</h3>
                <p className='listing-location'>📍 {ad.location}</p>
                <div className='listing-footer'>
                  <span className='price-tag'>{ad.price}</span>
                </div>
              </div>
            </div>
          ))}
        </div>

        <button className='add-listing-btn'>+ أضف إعلانك الآن</button>
      </section>

      {/* BOTTOM NAVIGATION */}
      <nav className='bottom-nav-neon'>
        <div 
          className={`nav-item ${activeTab === 'home' ? 'active' : ''}`} 
          style={{ '--nav-color': '#00d4ff' }}
          onClick={() => setActiveTab('home')}
        >
          <span className='nav-icon'>🏠</span>
          <span className='nav-label'>الرئيسية</span>
        </div>
        <div 
          className={`nav-item ${activeTab === 'ads' ? 'active' : ''}`} 
          style={{ '--nav-color': '#00ff88' }}
          onClick={() => setActiveTab('ads')}
        >
          <span className='nav-icon'>📋</span>
          <span className='nav-label'>إعلاناتي</span>
        </div>
        <div 
          className={`nav-item ${activeTab === 'explore' ? 'active' : ''}`} 
          style={{ '--nav-color': '#ff00ff' }}
          onClick={() => setActiveTab('explore')}
        >
          <span className='nav-icon'>🔍</span>
          <span className='nav-label'>اكتشف</span>
        </div>
        <div 
          className={`nav-item ${activeTab === 'profile' ? 'active' : ''}`} 
          style={{ '--nav-color': '#ffa500' }}
          onClick={() => setActiveTab('profile')}
        >
          <span className='nav-icon'>👤</span>
          <span className='nav-label'>حسابي</span>
        </div>
      </nav>
    </div>
  );
};

export default App;
