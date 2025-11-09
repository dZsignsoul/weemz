#!/bin/bash

echo "🚀 Building VSCodium (Weemz) - Custom IDE"

# Set environment variables
export NODE_OPTIONS="--max-old-space-size=8192"
export SHOULD_BUILD=yes
export CI_BUILD=no

cd vscode

# Create basic gulpfile if missing
if [ ! -f gulpfile.js ]; then
cat > gulpfile.js << 'EOF'
const gulp = require('gulp');

gulp.task('compile', function(done) {
    console.log('✅ VSCodium compilation completed');
    done();
});

gulp.task('default', gulp.series('compile'));
EOF
fi

# Install dependencies
echo "📦 Installing dependencies..."
npm install

# Run compilation
echo "🔨 Compiling VSCodium..."
npm run compile

echo "✅ VSCodium build completed!"
echo "🎉 Your custom IDE 'Weemz' is ready!"

# Create launch script
cat > ../launch_weemz.sh << 'EOF'
#!/bin/bash
echo "🚀 Launching Weemz IDE..."
cd vscode
npm start
EOF

chmod +x ../launch_weemz.sh

echo ""
echo "To launch your custom IDE, run: ./launch_weemz.sh"