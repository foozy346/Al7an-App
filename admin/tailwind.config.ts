import type { Config } from 'tailwindcss';

const config: Config = {
  content: ['./src/**/*.{ts,tsx,mdx}'],
  theme: {
    extend: {
      colors: {
        navy: {
          DEFAULT: '#002665',
          deep: '#001a4d',
          bright: '#0b3d91',
        },
        cream: '#fdf6ec',
        sand: '#f3e2ce',
        gold: '#c9a24a',
        ink: '#13233f',
      },
      fontFamily: {
        sans: ['Tajawal', 'Segoe UI', 'Tahoma', 'Arial', 'sans-serif'],
        coptic: ['Noto Sans Coptic', 'Tajawal', 'Segoe UI', 'sans-serif'],
      },
      boxShadow: {
        soft: '0 18px 50px -24px rgba(0, 38, 101, 0.35)',
        card: '0 14px 36px -22px rgba(0, 38, 101, 0.28)',
      },
      backgroundImage: {
        'brand-gradient':
          'linear-gradient(135deg, #001a4d 0%, #002665 55%, #0b3d91 100%)',
      },
    },
  },
  plugins: [],
};

export default config;
