import { bootstrapApplication } from '@angular/platform-browser';
import { RouteReuseStrategy, provideRouter, withPreloading, PreloadAllModules } from '@angular/router';
import { IonicRouteStrategy, provideIonicAngular } from '@ionic/angular/standalone';
import { isPlatform } from '@ionic/angular/standalone';

// Import ionicons for proper loading
import { addIcons } from 'ionicons';
import { 
  add,
  addOutline, 
  checkmarkOutline, 
  trashOutline, 
  createOutline, 
  listOutline,
  timeOutline,
  calendarOutline,
  alertCircleOutline,
  informationCircleOutline,
  homeOutline,
  settingsOutline,
  closeOutline,
  chevronBackOutline,
  menuOutline,
  // Common icons for list selection
  briefcaseOutline,
  schoolOutline,
  heartOutline,
  starOutline,
  carOutline,
  restaurantOutline,
  fitnessOutline,
  gameControllerOutline,
  musicalNoteOutline,
  bookOutline,
  clipboardOutline,
  folderOutline,
  bagOutline,
  giftOutline,
  rocketOutline,
  bulbOutline,
  walletOutline,
  basketOutline,
  pawOutline,
  airplaneOutline
} from 'ionicons/icons';

import { routes } from './app/app.routes';
import { AppComponent } from './app/app.component';

// Initialize icons for iOS compatibility
addIcons({
  'add': add,
  'add-outline': addOutline,
  'checkmark-outline': checkmarkOutline,
  'trash-outline': trashOutline,
  'create-outline': createOutline,
  'list-outline': listOutline,
  'time-outline': timeOutline,
  'calendar-outline': calendarOutline,
  'alert-circle-outline': alertCircleOutline,
  'information-circle-outline': informationCircleOutline,
  'home-outline': homeOutline,
  'settings-outline': settingsOutline,
  'close-outline': closeOutline,
  'chevron-back-outline': chevronBackOutline,
  'menu-outline': menuOutline,
  // List selection icons
  'briefcase-outline': briefcaseOutline,
  'school-outline': schoolOutline,
  'heart-outline': heartOutline,
  'star-outline': starOutline,
  'car-outline': carOutline,
  'restaurant-outline': restaurantOutline,
  'fitness-outline': fitnessOutline,
  'game-controller-outline': gameControllerOutline,
  'musical-note-outline': musicalNoteOutline,
  'book-outline': bookOutline,
  'clipboard-outline': clipboardOutline,
  'folder-outline': folderOutline,
  'bag-outline': bagOutline,
  'gift-outline': giftOutline,
  'rocket-outline': rocketOutline,
  'bulb-outline': bulbOutline,
  'wallet-outline': walletOutline,
  'basket-outline': basketOutline,
  'paw-outline': pawOutline,
  'airplane-outline': airplaneOutline
});

// iOS WebKit touch fixes
if (isPlatform('ios')) {
  // Fix iOS touch delay
  document.addEventListener('touchstart', () => {}, { passive: true });
  
  // Fix iOS scroll momentum
  (document.documentElement.style as any).webkitOverflowScrolling = 'touch';
  
  // Fix iOS viewport height issues
  const setViewportHeight = () => {
    const vh = window.innerHeight * 0.01;
    document.documentElement.style.setProperty('--vh', `${vh}px`);
  };
  
  setViewportHeight();
  window.addEventListener('resize', setViewportHeight);
  window.addEventListener('orientationchange', () => {
    setTimeout(setViewportHeight, 100);
  });
}

bootstrapApplication(AppComponent, {
  providers: [
    { provide: RouteReuseStrategy, useClass: IonicRouteStrategy },
    provideIonicAngular({
      mode: isPlatform('ios') ? 'ios' : 'md',
      innerHTMLTemplatesEnabled: true,
      // iOS specific configurations
      ...(isPlatform('ios') && {
        swipeBackEnabled: false,
        animated: true
      }),
      // Ensure icons load properly on iOS
      useSetInputAPI: true
    }),
    provideRouter(routes, withPreloading(PreloadAllModules)),
  ],
});