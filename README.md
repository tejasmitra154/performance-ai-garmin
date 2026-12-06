# performance-ai-garmin
## App pitch
Performance AI is an easy to use and understand IOS application that allows garmin users to integrate their training alongside something that allows them to track and see their daily nutrition goals. The reason I wanted to create this was because as someone who strength trains regularly and runs, I felt Garmin's strength training log was lacking in terms of depth. So, I created the ability to where I could see my runs directly from garmin and also add in my strength training days alongside that. I also added in the ability to track nutrition so now I do not need to use multiple apps to achieve my goals of tracking my nutrition and training, I have one app to do it all. 
## Limitations
While I am very proud of the work I did on this app, I do have some limitations I would like to highlight. The first one is that I was not able to actually implement the AI coach I wanted to have in this app. It showed to be a much harder task than I originally thought and so I decided to submit this app as my final project without it for now. I will certainly go on to try and add this part of the app after submitting this final project. The other limitation is that data in terms of nutrition is lost when the app is closed. When I first started working on this app, I did not realize this would be an issue and then once testing started, this issue became apparent to me. This is also another part of my future directions for this app after I am complete with this project. 
## Artificial Intelligence Usage
To build this app, I used claude to be set up my MVVM structure and to help brainstorm the services and repositories needed for this app to work efficiently. I also used claude to help me test and debug how the Garmin API works since the user docs were not very developer friendly and took some time to understand. 
## Screenshots
### Home Dashboard
![alt text](home_screenshot.png)
### Training Dashboard
![alt text](training_screenshot.png)
### Nutrition Dashboard
![alt text](nutrition_screenshot.png)
### Profile Dashboard
![alt text](profile_screenshot.png)
## Core Features
### Home Dashboard
Garmin health metrics integration

Daily step count and calories burned

Resting heart rate and heart rate variability (HRV)

Sleep duration

Animated Body Battery visualization

Automatic and manual data refreshing
### Training
Automatic import of Garmin workout history

Manual workout logging

Weekly workout count and training duration

Animated weekly activity chart

Interactive workout details

Swipe-to-delete functionality for manual workouts
### Nutrition
Daily calorie and macronutrient tracking

Manual meal logging

Animated calorie progress ring

Protein, carbohydrate, and fat progress indicators

Date-based nutrition history

Personalized nutrition targets
### Profile
Customizable calorie and macronutrient targets

Cutting, maintenance, and gaining phases

Garmin account connection and disconnection

Obscured API key input

## MVVM Architecture Design

```mermaid
flowchart TD
    V["Views: Home, Training, Nutrition, Profile"]
    VM["ViewModels: ChangeNotifier and Provider"]
    M["Models"]
    R["GarminRepository"]
    S["GarminService"]
    A["Garmin Personal API"]
    RS["RefreshService"]

    V -->|User interactions| VM
    VM -->|Reactive state updates| V
    VM -->|Manage data| M
    VM -->|Request data| R
    R -->|Transform responses| M
    R --> S
    S <-->|HTTP requests and responses| A
    RS -->|Periodic refresh events| VM
```

## Installation and Setup
### Prerequisites
macOS

Flutter SDK

Dart SDK

Xcode

iOS Simulator or physical iOS device

Garmin Personal API key for live Garmin functionality
### Build and Run
Clone this repository.

Navigate to the project directory.

Install project dependencies:

flutter pub get

Launch an iOS simulator or connect an iOS device.

Run the application:

flutter run

Navigate to the Profile tab.

Select Connect Garmin and enter a valid Garmin Personal API key.

Manual workout logging and nutrition tracking are available without a Garmin connection.

## Advanced Flutter Concepts

### Animations
Animations are used throughout the application to provide visual feedback and improve the presentation of fitness data.

Examples include:

    Animated Body Battery ring

    Animated calorie progress ring

    Animated macronutrient progress indicators

    Animated weekly training activity chart

### Gestures
Gesture-based interactions provide an intuitive mobile experience.

Examples include:

    Swipe-to-delete manual workout entries

    Swipe-to-delete meal entries

    Tap-to-view workout details

    Pull-to-refresh Garmin health and workout data

