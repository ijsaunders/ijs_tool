const gulp = require('gulp');
const htmlmin = require('gulp-htmlmin');
const cleanCSS = require('gulp-clean-css');
const terser = require('gulp-terser');
const rename = require('gulp-rename');
const favicons = require('gulp-favicons').default;
const imagemin = require('gulp-imagemin');

// HTML Task: Minify HTML and copy to public
function htmlTask() {
    return gulp.src(['src/**/*.html', '!src/favicons/**/*.html'])
        .pipe(htmlmin({ collapseWhitespace: true }))
        .pipe(gulp.dest('public'));
}

// CSS Task: Minify CSS and copy to public
function cssTask() {
    return gulp.src('src/css/**/*.css', { allowEmpty: true })
        .pipe(cleanCSS({ compatibility: 'ie8' }))
        .pipe(rename({ suffix: '.min' }))
        .pipe(gulp.dest('public/css'));
}

// JS Task: Minify JS and copy to public
function jsTask() {
    return gulp.src('src/js/**/*.js', { allowEmpty: true })
        .pipe(terser())
        .pipe(rename({ suffix: '.min' }))
        .pipe(gulp.dest('public/js'));
}

// Assets Task: Copy other assets (images, fonts) to public
function assetsTask() {
    return gulp.src([
        'src/**/*',
        '!src/**/*.html',
        '!src/css/**/*.css',
        '!src/js/**/*.js',
        '!src/favicons/**'
    ], { encoding: false })
        .pipe(gulp.dest('public'));
}

// Robots Task: Copy robots.txt to public
function robotsTask() {
    return gulp.src('src/robots.txt', { allowEmpty: true })
        .pipe(gulp.dest('public'));
}

// Copy Favicons Task: Copy generated favicons to public
function copyFaviconsTask() {
    return gulp.src(['src/favicons/output/**/*', '!src/favicons/output/*.html'], { encoding: false })
        .pipe(gulp.dest('public/favicons'));
}

// Generate Favicons Task (Ad-hoc)
function generateFaviconsTask() {
    return gulp.src('src/favicons/master.*', { encoding: false })
        .pipe(favicons({
            appName: 'My App',
            appShortName: 'App',
            appDescription: 'My App Website',
            developerName: 'Developer',
            developerURL: 'https://example.com/',
            background: '#ffffff',
            theme_color: '#ffffff',
            path: '/favicons/',
            display: 'standalone',
            orientation: 'portrait',
            scope: '/',
            start_url: '/?homescreen=1',
            version: 1.0,
            logging: false,
            html: 'favicons-tags.html',
            pipeHTML: true,
            replace: true,
            icons: {
                android: true,
                appleIcon: true,
                appleStartup: false,
                favicons: true,
                windows: true,
                yandex: false
            }
        }))
        .on('error', function (err) {
            console.error('Favicon Error:', err.message);
        })
        .pipe(imagemin())
        .pipe(gulp.dest('src/favicons/output'));
}

// Build Task: Run all tasks
const buildTask = gulp.parallel(htmlTask, cssTask, jsTask, assetsTask, robotsTask, copyFaviconsTask);

exports.html = htmlTask;
exports.css = cssTask;
exports.js = jsTask;
exports.assets = assetsTask;
exports.robots = robotsTask;
exports.copyFavicons = copyFaviconsTask;
exports['generate-favicons'] = generateFaviconsTask;
exports.build = buildTask;
exports.default = buildTask;
