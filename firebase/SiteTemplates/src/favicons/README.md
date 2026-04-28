# Favicons Generation

This folder contains the master logo and the output of the ad-hoc favicons generation task.
Because generating favicons is a slow process and the master logo rarely changes, we do not run this on every build. Instead, you run it manually when the logo changes.

## Usage Instructions

1. **Update Master Logo:**
   Replace the `master.svg` (or `master.png`) file in this folder with your high-resolution logo.

2. **Generate Favicons:**
   Open your terminal/command prompt, make sure you are in the project root directory, and run:
   ```bash
   npm run favicons
   ```
   Or if you prefer using Gulp directly:
   ```bash
   gulp generate-favicons
   ```

3. **Verify Output:**
   The task will create multiple icon formats, web manifests, and browser configs inside the `output/` subfolder. 
   It will also generate a `favicons-tags.html` file in this directory.

4. **Update HTML Head:**
   Open `favicons-tags.html`, copy all the `<link>` and `<meta>` tags, and paste them into the `<head>` section of your `src/index.html`.

5. **Build Project:**
   When you run your normal build command (`npm run build` or `gulp`), the contents of `src/favicons/output/` will automatically be copied to `public/favicons/`.

## Size Recommendations for Master Logo

For the best results, your master logo should be:
- **Dimensions:** At least `1024x1024` pixels (square). `512x512` is the minimum recommended size for PWA compatibility.
- **Format:** SVG is highly recommended as it scales perfectly. Otherwise, use a high-resolution PNG with a transparent background.
- **Safe Zone:** Keep important visual elements centered, leaving some padding around the edges (especially for circular masks used on some mobile devices).
