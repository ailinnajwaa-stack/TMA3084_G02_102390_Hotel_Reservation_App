# TMA3084_G02_102390_Hotel_Reservation_App

![CI](https://github.com/ailinnajwaa-stack/TMA3084_G02_102390_Hotel_Reservation_App/actions/workflows/ci.yml/badge.svg)

A Flutter hotel room reservation prototype built for **TMA3084 Lab 06**, featuring form validation, room preference selection, custom Material 3 styling, UI animations, automated unit/widget tests, and a GitHub Actions CI coverage pipeline.

## Features
- **Booking Form (`BookingFormPage`)**: Guest name and phone validation, check-in date picker, guest count slider (1–6), room preference `SegmentedButton` (Single, Double, Family), breakfast toggle, and hotel policy acceptance.
- **Room Catalogue (`RoomListPage`)**: Displays booking summary details and an expandable room comparison list (`ExpansionPanelList`) defaulting to the guest's preferred room.
- **Custom UI & Animations**: Custom emerald/teal `ColorScheme`, rounded `Card` containers, leading form icons, `AnimatedSize` transitions for inline validation and expansion panels, and `AnimatedSwitcher` for guest count updates.
