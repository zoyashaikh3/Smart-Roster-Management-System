/** @type {import('tailwindcss').Config} */
export default {
  content: ['./index.html', './src/**/*.{js,jsx,ts,tsx}'],
  theme: {
    extend: {
      colors: {
        navy: {
          900: '#0b1629',
          800: '#13223b',
          700: '#1c3152',
        },
      },
    },
  },
  plugins: [],
};
