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
