#!/bin/bash

# Roku Remote React Native App Setup Script
# This script helps set up and run the Roku remote control app

set -e # Exit on any error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# App configuration
APP_NAME="RokuRemoteApp"
PROJECT_DIR="./roku-remote-app"

# Function to print colored output
print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_header() {
    echo -e "${BLUE}================================${NC}"
    echo -e "${BLUE} Roku Remote App Setup${NC}"
    echo -e "${BLUE}================================${NC}"
    echo ""
}

# Function to setup npm for global installs without sudo
setup_npm_permissions() {
    print_status "Configuring npm for local user installation..."
    if [ ! -d "$HOME/.npm-global" ]; then
        mkdir -p "$HOME/.npm-global"
    fi
    npm config set prefix "$HOME/.npm-global"
    export PATH="$HOME/.npm-global/bin:$PATH"
    print_status "npm prefix set to $HOME/.npm-global"
}

# Function to check if a command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Function to check Node.js version
check_node_version() {
    if command_exists node; then
        NODE_VERSION=$(node --version | cut -d'v' -f2)
        MAJOR_VERSION=$(echo $NODE_VERSION | cut -d'.' -f1)
        if [ "$MAJOR_VERSION" -ge 16 ]; then
            print_status "Node.js version $NODE_VERSION is compatible"
            return 0
        else
            print_error "Node.js version $NODE_VERSION is too old. Please install Node.js 16 or higher"
            return 1
        fi
    else
        print_error "Node.js is not installed. Please install Node.js 16 or higher"
        return 1
    fi
}

# Function to install React Native CLI
install_react_native_cli() {
    if ! command_exists react-native; then
        print_status "Installing React Native CLI..."
        npm install -g @react-native-community/cli
    else
        print_status "React Native CLI is already installed"
    fi
}

# Function to install Expo CLI
install_expo_cli() {
    if ! command_exists expo; then
        print_status "Installing Expo CLI..."
        npm install -g @expo/cli
    else
        print_status "Expo CLI is already installed"
    fi
}

# Function to create new React Native project
create_project() {
    if [ -d "$PROJECT_DIR" ]; then
        print_warning "Project directory already exists. Skipping project creation."
        cd "$PROJECT_DIR"
    else
        print_status "Creating new React Native project..."
        npx @react-native-community/cli init "$APP_NAME"
        mv "$APP_NAME" "$PROJECT_DIR"
        cd "$PROJECT_DIR"
    fi
}

# Function to install dependencies
install_dependencies() {
    print_status "Installing project dependencies..."
    
    # Install required packages
    npm install react-native-linear-gradient
    npm install react-native-vector-icons
    
    # For iOS, install pods
    if [[ "$OSTYPE" == "darwin"* ]]; then
        print_status "Installing iOS dependencies..."
        cd ios && pod install && cd ..
    fi

    # Install web dependencies
    print_status "Installing web dependencies..."
    npm install react-native-web react-dom@19.1.0 react-native-web-linear-gradient
    npm install --save-dev @babel/core @babel/preset-env @babel/preset-react babel-loader html-webpack-plugin webpack webpack-cli webpack-dev-server url-loader babel-plugin-react-native-web
}

# Function to setup Android
setup_android() {
    print_status "Configuring Android setup..."
    
    # Check if Android SDK is available
    if [ -z "$ANDROID_HOME" ]; then
        print_warning "ANDROID_HOME environment variable is not set"
        print_warning "Please set up Android development environment"
        echo "export ANDROID_HOME=\$HOME/Android/Sdk" >> ~/.bashrc
        echo "export PATH=\$PATH:\$ANDROID_HOME/emulator" >> ~/.bashrc
        echo "export PATH=\$PATH:\$ANDROID_HOME/tools" >> ~/.bashrc
        echo "export PATH=\$PATH:\$ANDROID_HOME/tools/bin" >> ~/.bashrc
        echo "export PATH=\$PATH:\$ANDROID_HOME/platform-tools" >> ~/.bashrc
    else
        print_status "Android SDK found at: $ANDROID_HOME"
    fi
}

# Function to create the main app component
create_app_component() {
    print_status "Creating Roku Remote app component..."
    
    cat > App.tsx << 'EOF'
import React, { useState } from 'react';
import {
  View,
  Text,
  TouchableOpacity,
  StyleSheet,
  StatusBar,
  SafeAreaView,
  Alert,
} from 'react-native';
import LinearGradient from 'react-native-linear-gradient';

const App = () => {
  const [selectedRoom, setSelectedRoom] = useState('Bedroom');
  const [isPlaying, setIsPlaying] = useState(false);
  const [volume, setVolume] = useState(50);
  const [isMuted, setIsMuted] = useState(false);

  // Event handlers with dummy data
  const handleRoomChange = () => {
    const rooms = ['Bedroom', 'Living Room', 'Kitchen', 'Den'];
    const currentIndex = rooms.indexOf(selectedRoom);
    const nextIndex = (currentIndex + 1) % rooms.length;
    setSelectedRoom(rooms[nextIndex]);
    Alert.alert('Room Changed', `Switched to ${rooms[nextIndex]}`);
  };

  const handleDirectionalPress = (direction: string) => {
    Alert.alert('Navigation', `Pressed ${direction} button`);
  };

  const handleOkPress = () => {
    Alert.alert('OK Button', 'Selected current item');
  };

  const handlePlayPause = () => {
    setIsPlaying(!isPlaying);
    Alert.alert('Media Control', isPlaying ? 'Paused' : 'Playing');
  };

  const handleVolumeControl = (action: string) => {
    if (action === 'mute') {
      setIsMuted(!isMuted);
      Alert.alert('Volume', isMuted ? 'Unmuted' : 'Muted');
    } else if (action === 'down') {
      const newVolume = Math.max(0, volume - 10);
      setVolume(newVolume);
      Alert.alert('Volume', `Volume: ${newVolume}%`);
    } else if (action === 'up') {
      const newVolume = Math.min(100, volume + 10);
      setVolume(newVolume);
      Alert.alert('Volume', `Volume: ${newVolume}%`);
    }
  };

  return (
    <SafeAreaView style={styles.container}>
      <StatusBar barStyle="light-content" backgroundColor="#1a1a2e" />
      
      {/* Header */}
      <View style={styles.header}>
        <TouchableOpacity style={styles.closeButton}>
          <Text style={styles.closeButtonText}>×</Text>
        </TouchableOpacity>
        
        <TouchableOpacity onPress={handleRoomChange} style={styles.roomSelector}>
          <View style={styles.roomIndicator} />
          <Text style={styles.roomText}>{selectedRoom}</Text>
          <Text style={styles.dropdownArrow}>▼</Text>
        </TouchableOpacity>
        
        <TouchableOpacity style={styles.powerButton}>
          <Text style={styles.powerButtonText}>⏻</Text>
        </TouchableOpacity>
      </View>

      {/* D-Pad */}
      <View style={styles.dPadContainer}>
        <LinearGradient
          colors={['#8b5cf6', '#7c3aed']}
          style={styles.dPad}
        >
          <TouchableOpacity
            onPress={() => handleDirectionalPress('up')}
            style={[styles.dPadButton, styles.dPadUp]}
          >
            <Text style={styles.dPadArrow}>▲</Text>
          </TouchableOpacity>
          
          <View style={styles.dPadMiddle}>
            <TouchableOpacity
              onPress={() => handleDirectionalPress('left')}
              style={[styles.dPadButton, styles.dPadLeft]}
            >
              <Text style={styles.dPadArrow}>◀</Text>
            </TouchableOpacity>
            
            <TouchableOpacity onPress={handleOkPress} style={styles.okButton}>
              <Text style={styles.okText}>OK</Text>
            </TouchableOpacity>
            
            <TouchableOpacity
              onPress={() => handleDirectionalPress('right')}
              style={[styles.dPadButton, styles.dPadRight]}
            >
              <Text style={styles.dPadArrow}>▶</Text>
            </TouchableOpacity>
          </View>
          
          <TouchableOpacity
            onPress={() => handleDirectionalPress('down')}
            style={[styles.dPadButton, styles.dPadDown]}
          >
            <Text style={styles.dPadArrow}>▼</Text>
          </TouchableOpacity>
        </LinearGradient>
      </View>

      {/* Media Controls */}
      <View style={styles.mediaControls}>
        <TouchableOpacity onPress={handlePlayPause} style={styles.controlButton}>
          <Text style={styles.controlIcon}>{isPlaying ? '⏸' : '▶'}</Text>
        </TouchableOpacity>
        <TouchableOpacity onPress={() => handleVolumeControl('mute')} style={styles.controlButton}>
          <Text style={styles.controlIcon}>{isMuted ? '🔇' : '🔊'}</Text>
        </TouchableOpacity>
      </View>

      {/* Bottom Section */}
      <View style={styles.bottomSection}>
        <Text style={styles.myRokuTitle}>My Roku</Text>
        <Text style={styles.myRokuSubtitle}>Continue Watching, Save List, Apps & more</Text>
      </View>
    </SafeAreaView>
  );
};

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: '#1a1a2e',
    paddingHorizontal: 20,
  },
  header: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    paddingVertical: 20,
  },
  closeButton: {
    width: 40,
    height: 40,
    justifyContent: 'center',
    alignItems: 'center',
  },
  closeButtonText: {
    color: 'white',
    fontSize: 24,
    fontWeight: '300',
  },
  roomSelector: {
    flexDirection: 'row',
    alignItems: 'center',
    flex: 1,
    justifyContent: 'center',
  },
  roomIndicator: {
    width: 8,
    height: 8,
    borderRadius: 4,
    backgroundColor: '#00ff88',
    marginRight: 8,
  },
  roomText: {
    color: 'white',
    fontSize: 18,
    fontWeight: '400',
    marginRight: 8,
  },
  dropdownArrow: {
    color: 'white',
    fontSize: 12,
  },
  powerButton: {
    width: 40,
    height: 40,
    justifyContent: 'center',
    alignItems: 'center',
  },
  powerButtonText: {
    color: '#ff4757',
    fontSize: 24,
  },
  dPadContainer: {
    alignItems: 'center',
    marginVertical: 50,
  },
  dPad: {
    width: 200,
    height: 200,
    borderRadius: 20,
    position: 'relative',
  },
  dPadButton: {
    position: 'absolute',
    justifyContent: 'center',
    alignItems: 'center',
  },
  dPadUp: {
    top: 10,
    left: 75,
    width: 50,
    height: 50,
  },
  dPadDown: {
    bottom: 10,
    left: 75,
    width: 50,
    height: 50,
  },
  dPadLeft: {
    left: 10,
    top: 75,
    width: 50,
    height: 50,
  },
  dPadRight: {
    right: 10,
    top: 75,
    width: 50,
    height: 50,
  },
  dPadMiddle: {
    position: 'absolute',
    top: 0,
    left: 0,
    right: 0,
    bottom: 0,
    justifyContent: 'center',
    alignItems: 'center',
  },
  dPadArrow: {
    color: 'white',
    fontSize: 20,
    fontWeight: 'bold',
  },
  okButton: {
    width: 80,
    height: 80,
    borderRadius: 40,
    backgroundColor: 'rgba(255, 255, 255, 0.2)',
    justifyContent: 'center',
    alignItems: 'center',
    borderWidth: 2,
    borderColor: 'white',
  },
  okText: {
    color: 'white',
    fontSize: 18,
    fontWeight: 'bold',
  },
  mediaControls: {
    flexDirection: 'row',
    justifyContent: 'space-around',
    marginVertical: 30,
  },
  controlButton: {
    backgroundColor: '#333366',
    width: 80,
    height: 50,
    borderRadius: 8,
    justifyContent: 'center',
    alignItems: 'center',
  },
  controlIcon: {
    color: 'white',
    fontSize: 18,
  },
  bottomSection: {
    flex: 1,
    justifyContent: 'flex-end',
    alignItems: 'center',
    paddingBottom: 40,
  },
  myRokuTitle: {
    color: 'white',
    fontSize: 24,
    fontWeight: 'bold',
    marginBottom: 5,
  },
  myRokuSubtitle: {
    color: '#888',
    fontSize: 14,
  },
});

export default App;
EOF
}

# Function to set up web support
setup_web() {
    print_status "Setting up web support..."

    # Create webpack config
    cat > webpack.config.js << 'EOF'
const path = require('path');
const HtmlWebpackPlugin = require('html-webpack-plugin');

const appDirectory = path.resolve(__dirname);
const {presets} = require(`${appDirectory}/babel.config.js`);

const babelLoaderConfiguration = {
  test: /\.(js|jsx|ts|tsx)$/,
  include: [
    path.resolve(appDirectory, 'index.web.js'),
    path.resolve(appDirectory, 'App.tsx'),
    path.resolve(appDirectory, 'src'),
  ],
  use: {
    loader: 'babel-loader',
    options: {
      cacheDirectory: true,
      presets,
      plugins: ['react-native-web'],
    },
  },
};

const imageLoaderConfiguration = {
  test: /\.(gif|jpe?g|png|svg)$/,
  use: {
    loader: 'url-loader',
    options: {
      name: '[name].[ext]',
    },
  },
};

module.exports = {
  entry: {
    app: path.join(appDirectory, 'index.web.js'),
  },
  output: {
    path: path.resolve(appDirectory, 'dist'),
    filename: 'app.bundle.js',
  },
  resolve: {
    extensions: ['.web.js', '.js', '.web.ts', '.ts', '.web.tsx', '.tsx'],
    alias: {
      'react-native$': 'react-native-web',
      'react-native-linear-gradient': 'react-native-web-linear-gradient',
    },
  },
  module: {
    rules: [
      babelLoaderConfiguration,
      imageLoaderConfiguration,
    ],
  },
  plugins: [
    new HtmlWebpackPlugin({
      template: path.join(appDirectory, 'index.html'),
    }),
  ],
  devServer: {
    static: {
      directory: path.join(__dirname, 'dist'),
    },
    compress: true,
    port: 8080,
  },
};
EOF

    # Create index.html
    cat > index.html << 'EOF'
<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8">
  <title>Roku Remote</title>
  <style>
    #root {
      height: 100%;
    }
  </style>
</head>
<body>
  <div id="root"></div>
</body>
</html>
EOF

    # Create index.web.js
    cat > index.web.js << 'EOF'
import { AppRegistry } from 'react-native';
import App from './App';
import { name as appName } from './app.json';

AppRegistry.registerComponent(appName, () => App);

AppRegistry.runApplication(appName, {
  rootTag: document.getElementById('root'),
});
EOF
}

# Function to run the app
run_app() {
    print_status "Starting the React Native app..."
    
    echo ""
    echo "Choose how to run the app:"
    echo "1) Android (npx react-native run-android)"
    echo "2) iOS (npx react-native run-ios)"
    echo "3) Metro bundler only (npx react-native start)"
    echo "4) Web (webpack-dev-server)"
    echo ""
    read -p "Enter your choice (1-4): " choice
    
    case $choice in
        1)
            print_status "Running on Android..."
            npx react-native run-android
            ;;
        2)
            if [[ "$OSTYPE" == "darwin"* ]]; then
                print_status "Running on iOS..."
                npx react-native run-ios
            else
                print_error "iOS development is only available on macOS"
            fi
            ;;
        3)
            print_status "Starting Metro bundler..."
            npx react-native start
            ;;
        *)
            print_error "Invalid choice"
            ;;
        4)
            print_status "Starting web server..."
            npx webpack-dev-server --mode development
            ;;
    esac
}

# Function to show usage
show_usage() {
    echo "Usage: $0 [OPTION]"
    echo ""
    echo "Options:"
    echo " setup - Set up the complete React Native project"
    echo " run - Run the existing project (Android, iOS, Metro)"
    echo " run-web - Run the existing project in a web browser"
    echo " clean - Clean the project (reset cache)"
    echo " help - Show this help message"
    echo ""
}

# Function to clean project
clean_project() {
    print_status "Cleaning project..."
    
    if [ -d "$PROJECT_DIR" ]; then
        cd "$PROJECT_DIR"
        
        # Clean npm cache
        npm start -- --reset-cache
        
        # Clean React Native cache
        npx react-native start --reset-cache
        
        # Clean Android build (if exists)
        if [ -d "android" ]; then
            cd android && ./gradlew clean && cd ..
        fi
        
        # Clean iOS build (if exists and on macOS)
        if [[ "$OSTYPE" == "darwin"* ]] && [ -d "ios" ]; then
            cd ios && xcodebuild clean && cd ..
        fi
        
        print_status "Project cleaned successfully"
    else
        print_error "Project directory not found"
    fi
}

# Main script execution
main() {
    print_header
    
    case "${1:-setup}" in
        setup)
            print_status "Starting React Native Roku Remote app setup..."
            
            # Check prerequisites
            check_node_version || exit 1
            
            # Configure npm for local installation
            setup_npm_permissions

            # Install CLI tools
            install_react_native_cli
            install_expo_cli
            
            # Create project
            create_project
            
            # Install dependencies
            install_dependencies
            
            # Setup platform-specific configurations
            setup_android
            
            # Create app component
            create_app_component
            
            # Setup web support
            setup_web

            print_status "Setup completed successfully!"
            echo ""
            print_status "To run the app:"
            echo " cd $PROJECT_DIR"
            echo " npx react-native run-android # For Android"
            echo " npx react-native run-ios # For iOS (macOS only)"
            echo ""
            print_status "Or use: $0 run"
            ;;
        run)
            if [ -d "$PROJECT_DIR" ]; then
                cd "$PROJECT_DIR"
                run_app
            else
                print_error "Project not found. Run '$0 setup' first."
            fi
            ;;
        clean)
            clean_project
            ;;
        run-web)
            if [ -d "$PROJECT_DIR" ]; then
                cd "$PROJECT_DIR"
                print_status "Starting web server..."
                npx webpack-dev-server --mode development
            else
                print_error "Project not found. Run '$0 setup' first."
            fi
            ;;
        help)
            show_usage
            ;;
        *)
            print_error "Unknown option: $1"
            show_usage
            exit 1
            ;;
    esac
}

# Execute main function with all arguments
main "$@"
