import requests
import json

def test_weather_api():
    # URL from weather_service.dart
    base_url = 'https://api.open-meteo.com/v1/forecast'
    # Default coordinates (Bangkok approx, or similar) - just testing structure
    lat = 13.7563
    long = 100.5018
    
    url = f"{base_url}?latitude={lat}&longitude={long}&current=temperature_2m,relative_humidity_2m"
    
    print(f"Testing URL: {url}")
    
    try:
        response = requests.get(url)
        print(f"Status Code: {response.status_code}")
        
        if response.status_code == 200:
            data = response.json()
            print("Response JSON:")
            print(json.dumps(data, indent=2))
            
            # Check for fields expected by the app
            if 'current' in data:
                current = data['current']
                print(f"\nTemperature: {current.get('temperature_2m')}")
                print(f"Humidity: {current.get('relative_humidity_2m')}")
            else:
                print("\n'current' key not found in response!")
        else:
            print(f"Error: {response.text}")
            
    except Exception as e:
        print(f"Exception: {e}")

if __name__ == "__main__":
    test_weather_api()
