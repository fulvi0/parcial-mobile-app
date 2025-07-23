import type { CapacitorConfig } from '@capacitor/cli';

const config: CapacitorConfig = {
  appId: 'com.taskmaster.pro',
  appName: 'TaskMaster Pro',
  webDir: 'www',
  server: {
    androidScheme: 'https'
  },
  ios: {
    // Critical iOS viewport and safe area configuration
    contentInset: 'automatic',
    scrollEnabled: true,
    
    // Fix iOS keyboard and viewport issues
    preferredContentMode: 'mobile',
    
    // Enable safe area handling
    handleSafeArea: true,
    
    // iOS WebView configuration for better performance
    limitsNavigationsToAppBoundDomains: false,
    
    // Fix iOS scroll and touch issues
    webContentsDebuggingEnabled: false
  },
  plugins: {
    Keyboard: {
      resize: 'ionic',
      style: 'dark',
      resizeOnFullScreen: true
    },
    StatusBar: {
      style: 'default',
      backgroundColor: '#ffffff',
      overlaysWebView: false
    },
    SplashScreen: {
      launchShowDuration: 2000,
      backgroundColor: '#ffffff',
      androidScaleType: 'CENTER_CROP',
      splashFullScreen: true,
      splashImmersive: false
    }
  }
};

export default config;
