import 'package:flutter/material.dart';
import 'package:smart_home_app/features/home/screens/home_screen.dart';

class SetupFlowScreen extends StatefulWidget {
  const SetupFlowScreen({super.key});

  @override
  State<SetupFlowScreen> createState() => _SetupFlowScreenState();
}

class _SetupFlowScreenState extends State<SetupFlowScreen> {
  static const _primary = Color(0xFF3F57E8);
  static const _background = Color(0xFFF4F4F6);

  int currentStep = 0;
  String searchText = '';
  String selectedCountry = 'United States of America';
  final homeNameController = TextEditingController(text: 'My Home');
  final addressController = TextEditingController(
    text: '701 7th Ave, New York, 10036, USA',
  );

  final Set<String> selectedRooms = {
    'Living Room',
    'Bedroom',
    'Bathroom',
    'Kitchen',
    'Dining Room',
    'Backyard',
  };

  final List<_Country> countries = const [
    _Country('Afghanistan', '🇦🇫'),
    _Country('Albania', '🇦🇱'),
    _Country('Algeria', '🇩🇿'),
    _Country('Andorra', '🇦🇩'),
    _Country('Angola', '🇦🇴'),
    _Country('Antigua and Barbuda', '🇦🇬'),
    _Country('Argentina', '🇦🇷'),
    _Country('Armenia', '🇦🇲'),
    _Country('Australia', '🇦🇺'),
    _Country('Austria', '🇦🇹'),
    _Country('Azerbaijan', '🇦🇿'),
    _Country('Bahamas', '🇧🇸'),
    _Country('Bahrain', '🇧🇭'),
    _Country('Bangladesh', '🇧🇩'),
    _Country('Barbados', '🇧🇧'),
    _Country('Belarus', '🇧🇾'),
    _Country('Belgium', '🇧🇪'),
    _Country('Belize', '🇧🇿'),
    _Country('Benin', '🇧🇯'),
    _Country('Bhutan', '🇧🇹'),
    _Country('Bolivia', '🇧🇴'),
    _Country('Bosnia and Herzegovina', '🇧🇦'),
    _Country('Botswana', '🇧🇼'),
    _Country('Brazil', '🇧🇷'),
    _Country('Brunei', '🇧🇳'),
    _Country('Bulgaria', '🇧🇬'),
    _Country('Burkina Faso', '🇧🇫'),
    _Country('Burundi', '🇧🇮'),
    _Country('Cabo Verde', '🇨🇻'),
    _Country('Cambodia', '🇰🇭'),
    _Country('Cameroon', '🇨🇲'),
    _Country('Canada', '🇨🇦'),
    _Country('Central African Republic', '🇨🇫'),
    _Country('Chad', '🇹🇩'),
    _Country('Chile', '🇨🇱'),
    _Country('China', '🇨🇳'),
    _Country('Colombia', '🇨🇴'),
    _Country('Comoros', '🇰🇲'),
    _Country('Congo', '🇨🇬'),
    _Country('Costa Rica', '🇨🇷'),
    _Country('Croatia', '🇭🇷'),
    _Country('Cuba', '🇨🇺'),
    _Country('Cyprus', '🇨🇾'),
    _Country('Czech Republic', '🇨🇿'),
    _Country('Denmark', '🇩🇰'),
    _Country('Djibouti', '🇩🇯'),
    _Country('Dominica', '🇩🇲'),
    _Country('Dominican Republic', '🇩🇴'),
    _Country('East Timor', '🇹🇱'),
    _Country('Ecuador', '🇪🇨'),
    _Country('Egypt', '🇪🇬'),
    _Country('El Salvador', '🇸🇻'),
    _Country('Equatorial Guinea', '🇬🇶'),
    _Country('Eritrea', '🇪🇷'),
    _Country('Estonia', '🇪🇪'),
    _Country('Eswatini', '🇸🇿'),
    _Country('Ethiopia', '🇪🇹'),
    _Country('Fiji', '🇫🇯'),
    _Country('Finland', '🇫🇮'),
    _Country('France', '🇫🇷'),
    _Country('Gabon', '🇬🇦'),
    _Country('Gambia', '🇬🇲'),
    _Country('Georgia', '🇬🇪'),
    _Country('Germany', '🇩🇪'),
    _Country('Ghana', '🇬🇭'),
    _Country('Greece', '🇬🇷'),
    _Country('Grenada', '🇬🇩'),
    _Country('Guatemala', '🇬🇹'),
    _Country('Guinea', '🇬🇳'),
    _Country('Guinea-Bissau', '🇬🇼'),
    _Country('Guyana', '🇬🇾'),
    _Country('Haiti', '🇭🇹'),
    _Country('Honduras', '🇭🇳'),
    _Country('Hungary', '🇭🇺'),
    _Country('Iceland', '🇮🇸'),
    _Country('India', '🇮🇳'),
    _Country('Indonesia', '🇮🇩'),
    _Country('Iran', '🇮🇷'),
    _Country('Iraq', '🇮🇶'),
    _Country('Ireland', '🇮🇪'),
    _Country('Israel', '🇮🇱'),
    _Country('Italy', '🇮🇹'),
    _Country('Jamaica', '🇯🇲'),
    _Country('Japan', '🇯🇵'),
    _Country('Jordan', '🇯🇴'),
    _Country('Kazakhstan', '🇰🇿'),
    _Country('Kenya', '🇰🇪'),
    _Country('Kiribati', '🇰🇮'),
    _Country('Korea, North', '🇰🇵'),
    _Country('Korea, South', '🇰🇷'),
    _Country('Kosovo', '🇽🇰'),
    _Country('Kuwait', '🇰🇼'),
    _Country('Kyrgyzstan', '🇰🇬'),
    _Country('Laos', '🇱🇦'),
    _Country('Latvia', '🇱🇻'),
    _Country('Lebanon', '🇱🇧'),
    _Country('Lesotho', '🇱🇸'),
    _Country('Liberia', '🇱🇷'),
    _Country('Libya', '🇱🇾'),
    _Country('Liechtenstein', '🇱🇮'),
    _Country('Lithuania', '🇱🇹'),
    _Country('Luxembourg', '🇱🇺'),
    _Country('Madagascar', '🇲🇬'),
    _Country('Malawi', '🇲🇼'),
    _Country('Malaysia', '🇲🇾'),
    _Country('Maldives', '🇲🇻'),
    _Country('Mali', '🇲🇱'),
    _Country('Malta', '🇲🇹'),
    _Country('Marshall Islands', '🇲🇭'),
    _Country('Mauritania', '🇲🇷'),
    _Country('Mauritius', '🇲🇺'),
    _Country('Mexico', '🇲🇽'),
    _Country('Micronesia', '🇫🇲'),
    _Country('Moldova', '🇲🇩'),
    _Country('Monaco', '🇲🇨'),
    _Country('Mongolia', '🇲🇳'),
    _Country('Montenegro', '🇲🇪'),
    _Country('Morocco', '🇲🇦'),
    _Country('Mozambique', '🇲🇿'),
    _Country('Myanmar', '🇲🇲'),
    _Country('Namibia', '🇳🇦'),
    _Country('Nauru', '🇳🇷'),
    _Country('Nepal', '🇳🇵'),
    _Country('Netherlands', '🇳🇱'),
    _Country('New Zealand', '🇳🇿'),
    _Country('Nicaragua', '🇳🇮'),
    _Country('Niger', '🇳🇪'),
    _Country('Nigeria', '🇳🇬'),
    _Country('North Macedonia', '🇲🇰'),
    _Country('Norway', '🇳🇴'),
    _Country('Oman', '🇴🇲'),
    _Country('Pakistan', '🇵🇰'),
    _Country('Palau', '🇵🇼'),
    _Country('Palestine', '🇵🇸'),
    _Country('Panama', '🇵🇦'),
    _Country('Papua New Guinea', '🇵🇬'),
    _Country('Paraguay', '🇵🇾'),
    _Country('Peru', '🇵🇪'),
    _Country('Philippines', '🇵🇭'),
    _Country('Poland', '🇵🇱'),
    _Country('Portugal', '🇵🇹'),
    _Country('Qatar', '🇶🇦'),
    _Country('Romania', '🇷🇴'),
    _Country('Russia', '🇷🇺'),
    _Country('Rwanda', '🇷🇼'),
    _Country('Saint Kitts and Nevis', '🇰🇳'),
    _Country('Saint Lucia', '🇱🇨'),
    _Country('Saint Vincent and the Grenadines', '🇻🇨'),
    _Country('Samoa', '🇼🇸'),
    _Country('San Marino', '🇸🇲'),
    _Country('Sao Tome and Principe', '🇸🇹'),
    _Country('Saudi Arabia', '🇸🇦'),
    _Country('Senegal', '🇸🇳'),
    _Country('Serbia', '🇷🇸'),
    _Country('Seychelles', '🇸🇨'),
    _Country('Sierra Leone', '🇸🇱'),
    _Country('Singapore', '🇸🇬'),
    _Country('Slovakia', '🇸🇰'),
    _Country('Slovenia', '🇸🇮'),
    _Country('Solomon Islands', '🇸🇧'),
    _Country('Somalia', '🇸🇴'),
    _Country('South Africa', '🇿🇦'),
    _Country('South Sudan', '🇸🇸'),
    _Country('Spain', '🇪🇸'),
    _Country('Sri Lanka', '🇱🇰'),
    _Country('Sudan', '🇸🇩'),
    _Country('Suriname', '🇸🇷'),
    _Country('Sweden', '🇸🇪'),
    _Country('Switzerland', '🇨🇭'),
    _Country('Syria', '🇸🇾'),
    _Country('Taiwan', '🇹🇼'),
    _Country('Tajikistan', '🇹🇯'),
    _Country('Tanzania', '🇹🇿'),
    _Country('Thailand', '🇹🇭'),
    _Country('Togo', '🇹🇬'),
    _Country('Tonga', '🇹🇴'),
    _Country('Trinidad and Tobago', '🇹🇹'),
    _Country('Tunisia', '🇹🇳'),
    _Country('Turkey', '🇹🇷'),
    _Country('Turkmenistan', '🇹🇲'),
    _Country('Tuvalu', '🇹🇻'),
    _Country('Uganda', '🇺🇬'),
    _Country('Ukraine', '🇺🇦'),
    _Country('United Arab Emirates', '🇦🇪'),
    _Country('United Kingdom', '🇬🇧'),
    _Country('United States of America', '🇺🇸'),
    _Country('Uruguay', '🇺🇾'),
    _Country('Uzbekistan', '🇺🇿'),
    _Country('Vanuatu', '🇻🇺'),
    _Country('Vatican City', '🇻🇦'),
    _Country('Venezuela', '🇻🇪'),
    _Country('Vietnam', '🇻🇳'),
    _Country('Yemen', '🇾🇪'),
    _Country('Zambia', '🇿🇲'),
    _Country('Zimbabwe', '🇿🇼'),
  ];

  final List<_RoomItem> rooms = const [
    _RoomItem('Living Room', Icons.chair_outlined),
    _RoomItem('Bedroom', Icons.bed_outlined),
    _RoomItem('Bathroom', Icons.bathtub_outlined),
    _RoomItem('Kitchen', Icons.soup_kitchen_outlined),
    _RoomItem('Study Room', Icons.school_outlined),
    _RoomItem('Dining Room', Icons.restaurant_outlined),
    _RoomItem('Backyard', Icons.yard_outlined),
    _RoomItem('Add Room', Icons.add_circle_outline),
  ];

  @override
  void dispose() {
    homeNameController.dispose();
    addressController.dispose();
    super.dispose();
  }

  List<_Country> get filteredCountries {
    if (searchText.trim().isEmpty) {
      return countries;
    }
    final keyword = searchText.toLowerCase();
    return countries
        .where((country) => country.name.toLowerCase().contains(keyword))
        .toList();
  }

  Future<void> _continueFlow() async {
    if (currentStep < 3) {
      setState(() {
        currentStep += 1;
      });
      return;
    }

    final allow = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const _EnableLocationDialog(),
    );

    if (!mounted) {
      return;
    }

    if (allow != null) {
      Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: (_) => const SetupDoneScreen()));
    }
  }

  void _skipFlow() {
    if (currentStep < 3) {
      setState(() {
        currentStep += 1;
      });
      return;
    }
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const SetupDoneScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 10),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () {
                      if (currentStep == 0) {
                        Navigator.of(context).maybePop();
                      } else {
                        setState(() {
                          currentStep -= 1;
                        });
                      }
                    },
                    icon: const Icon(Icons.arrow_back, size: 26),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(100),
                      child: LinearProgressIndicator(
                        minHeight: 10,
                        value: (currentStep + 1) / 4,
                        color: _primary,
                        backgroundColor: const Color(0xFFE0E0E0),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    '${currentStep + 1} / 4',
                    style: const TextStyle(
                      fontSize: 34 / 2,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                child: _buildStepContent(),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(24, 14, 24, 18),
              decoration: const BoxDecoration(
                color: _background,
                border: Border(top: BorderSide(color: Color(0xFFE3E3E3))),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 58,
                      child: ElevatedButton(
                        onPressed: _skipFlow,
                        style: ElevatedButton.styleFrom(
                          elevation: 0,
                          backgroundColor: const Color(0xFFE1E3EE),
                          foregroundColor: _primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        child: const Text('Skip'),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: SizedBox(
                      height: 58,
                      child: ElevatedButton(
                        onPressed: _continueFlow,
                        style: ElevatedButton.styleFrom(
                          elevation: 0,
                          backgroundColor: _primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        child: const Text('Continue'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepContent() {
    switch (currentStep) {
      case 0:
        return _buildCountryStep();
      case 1:
        return _buildHomeNameStep();
      case 2:
        return _buildRoomsStep();
      default:
        return _buildLocationStep();
    }
  }

  Widget _buildCountryStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 14),
        const Center(
          child: Text(
            'Select Country of Origin',
            style: TextStyle(fontSize: 46 / 2, fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(height: 10),
        const Center(
          child: Text(
            'Let\'s start by selecting the country where your\nsmart haven resides.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 36 / 2,
              color: Color(0xFF4A4A4A),
              height: 1.45,
            ),
          ),
        ),
        const SizedBox(height: 24),
        Container(
          height: 62,
          decoration: BoxDecoration(
            color: const Color(0xFFEFEFF2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: TextField(
            onChanged: (value) {
              setState(() {
                searchText = value;
              });
            },
            decoration: InputDecoration(
              border: InputBorder.none,
              hintText: 'Search Country...',
              hintStyle: const TextStyle(
                color: Color(0xFF9A9A9A),
                fontSize: 32 / 2,
              ),
              prefixIcon: const Icon(Icons.search, size: 24),
              suffixIcon: searchText.isNotEmpty
                  ? IconButton(
                      onPressed: () {
                        setState(() {
                          searchText = '';
                        });
                      },
                      icon: const Icon(Icons.close, size: 22),
                    )
                  : null,
            ),
          ),
        ),
        const SizedBox(height: 18),
        for (final country in filteredCountries)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                setState(() {
                  selectedCountry = country.name;
                });
              },
              child: Container(
                height: 84,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF4F4F6),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: selectedCountry == country.name
                        ? _primary
                        : const Color(0xFFD7D7D7),
                    width: selectedCountry == country.name ? 2 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Text(
                      country.flag,
                      style: const TextStyle(fontSize: 40 / 2),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        country.name,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    if (selectedCountry == country.name)
                      const Icon(Icons.check, color: _primary, size: 24),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildHomeNameStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 14),
        const Center(
          child: Text(
            'Add Home Name',
            style: TextStyle(fontSize: 46 / 2, fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(height: 10),
        const Center(
          child: Text(
            'Every smart home needs a name. What would\nyou like to call yours?',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 36 / 2,
              color: Color(0xFF4A4A4A),
              height: 1.45,
            ),
          ),
        ),
        const SizedBox(height: 24),
        Container(
          height: 62,
          decoration: BoxDecoration(
            color: const Color(0xFFEFEFF2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: TextField(
            controller: homeNameController,
            decoration: const InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 18,
              ),
            ),
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w500),
          ),
        ),
      ],
    );
  }

  Widget _buildRoomsStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 14),
        const Center(
          child: Text(
            'Add Rooms',
            style: TextStyle(fontSize: 46 / 2, fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(height: 10),
        const Center(
          child: Text(
            'Select the rooms in your house. Don\'t worry,\nyou can always add more later.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 36 / 2,
              color: Color(0xFF4A4A4A),
              height: 1.45,
            ),
          ),
        ),
        const SizedBox(height: 24),
        GridView.builder(
          itemCount: rooms.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.12,
          ),
          itemBuilder: (context, index) {
            final room = rooms[index];
            final selected = selectedRooms.contains(room.name);
            return InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                if (room.name == 'Add Room') {
                  return;
                }
                setState(() {
                  if (selected) {
                    selectedRooms.remove(room.name);
                  } else {
                    selectedRooms.add(room.name);
                  }
                });
              },
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFEFEFF2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Stack(
                  children: [
                    Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(room.icon, color: _primary, size: 34),
                          const SizedBox(height: 12),
                          Text(
                            room.name,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (selected && room.name != 'Add Room')
                      const Positioned(
                        right: 10,
                        top: 10,
                        child: CircleAvatar(
                          radius: 13,
                          backgroundColor: _primary,
                          child: Icon(
                            Icons.check,
                            color: Colors.white,
                            size: 15,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildLocationStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 14),
        const Center(
          child: Text(
            'Set Home Location',
            style: TextStyle(fontSize: 46 / 2, fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(height: 10),
        const Center(
          child: Text(
            'Pin your home\'s location to enhance location-\nbased features. Privacy is our priority.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 36 / 2,
              color: Color(0xFF4A4A4A),
              height: 1.45,
            ),
          ),
        ),
        const SizedBox(height: 22),
        Container(
          height: 430,
          decoration: BoxDecoration(
            color: const Color(0xFFE7E7E7),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Center(
            child: Icon(Icons.location_pin, color: _primary, size: 84),
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          'Address Details',
          style: TextStyle(fontSize: 34 / 2, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 10),
        Container(
          height: 62,
          decoration: BoxDecoration(
            color: const Color(0xFFEFEFF2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: TextField(
            controller: addressController,
            decoration: const InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 18,
              ),
            ),
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w500),
          ),
        ),
      ],
    );
  }
}

class SetupDoneScreen extends StatelessWidget {
  const SetupDoneScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F4F6),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(Icons.close, size: 32),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ),
            ),
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 120,
                        height: 120,
                        decoration: const BoxDecoration(
                          color: Color(0xFF3F57E8),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check,
                          color: Colors.white,
                          size: 56,
                        ),
                      ),
                      const SizedBox(height: 26),
                      const Text(
                        'Well Done!',
                        style: TextStyle(
                          fontSize: 48 / 2,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Congratulations! Your home is now a Smartify\nhaven. Start exploring and managing your\nsmart space with ease.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 36 / 2,
                          color: Color(0xFF4A4A4A),
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(24, 14, 24, 18),
              decoration: const BoxDecoration(
                color: Color(0xFFF4F4F6),
                border: Border(top: BorderSide(color: Color(0xFFE3E3E3))),
              ),
              child: SizedBox(
                width: double.infinity,
                height: 58,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute<void>(builder: (_) => const HomeScreen()),
                    (route) => false,
                  ),
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    backgroundColor: const Color(0xFF3F57E8),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: const Text('Get Started'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EnableLocationDialog extends StatelessWidget {
  const _EnableLocationDialog();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: const BoxDecoration(
                color: Color(0xFF3F57E8),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.location_on,
                color: Colors.white,
                size: 48,
              ),
            ),
            const SizedBox(height: 22),
            const Text(
              'Enable Location',
              style: TextStyle(fontSize: 42 / 2, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            const Text(
              'Please activate the location feature,\nso we can find your home address.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 34 / 2,
                color: Color(0xFF4A4A4A),
                height: 1.45,
              ),
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: ElevatedButton.styleFrom(
                  elevation: 0,
                  backgroundColor: const Color(0xFF3F57E8),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                ),
                child: const Text('Enable Location'),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(false),
                style: ElevatedButton.styleFrom(
                  elevation: 0,
                  backgroundColor: const Color(0xFFE1E3EE),
                  foregroundColor: const Color(0xFF3F57E8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                ),
                child: const Text('Not Now'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Country {
  const _Country(this.name, this.flag);

  final String name;
  final String flag;
}

class _RoomItem {
  const _RoomItem(this.name, this.icon);

  final String name;
  final IconData icon;
}
