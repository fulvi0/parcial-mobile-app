import { bootstrapApplication } from '@angular/platform-browser';
import { RouteReuseStrategy, provideRouter, withPreloading, PreloadAllModules } from '@angular/router';
import { IonicRouteStrategy, provideIonicAngular } from '@ionic/angular/standalone';
import { isPlatform } from '@ionic/angular/standalone';

import { routes } from './app/app.routes';
import { AppComponent } from './app/app.component';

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
      })
    }),
    provideRouter(routes, withPreloading(PreloadAllModules)),
  ],
});