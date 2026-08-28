const Map<String, Map<String, dynamic>> mockAuthResponses = {
  'emilys': {
    'id': 1,
    'username': 'emilys',
    'email': 'emily.johnson@x.dummyjson.com',
    'firstName': 'Emily',
    'lastName': 'Johnson',
    'gender': 'female',
    'image': 'https://dummyjson.com/icon/emilys/128',
    'accessToken': 'mock.access.token.emilys',
    'refreshToken': 'mock.refresh.token.emilys',
  },
  'michaelw': {
    'id': 2,
    'username': 'michaelw',
    'email': 'michael.williams@x.dummyjson.com',
    'firstName': 'Michael',
    'lastName': 'Williams',
    'gender': 'male',
    'image': 'https://dummyjson.com/icon/michaelw/128',
    'accessToken': 'mock.access.token.michaelw',
    'refreshToken': 'mock.refresh.token.michaelw',
  },
};

const Map<String, String> mockAuthPasswords = {
  'emilys': 'emilyspass',
  'michaelw': 'michaelwpass',
};
