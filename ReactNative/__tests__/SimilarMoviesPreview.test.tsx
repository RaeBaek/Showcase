import React from 'react';
import {render, screen} from '@testing-library/react-native';
import {NativeModules} from 'react-native';
import SimilarMoviesPreview from '../SimilarMoviesPreview';

beforeEach(() => {
  NativeModules.SimilarMoviesNavigation = {
    loadNextPage: jest.fn(),
    reportFirstRowLayout: jest.fn(),
    selectMovie: jest.fn(),
  };
});

afterEach(() => {
  delete NativeModules.SimilarMoviesNavigation;
});

test('renders the title of a movie passed from iOS', async () => {
  await render(
    <SimilarMoviesPreview
      movies={[
        {id: 1, title: '테스트 영화', originalTitle: null, posterURL: null},
      ]}
      page={1}
      totalPages={1}
      hasMore={false}
      requestID="test-request"
    />,
  );

  expect(screen.getByText('비슷한 작품')).toBeOnTheScreen();
  expect(screen.getByText('테스트 영화')).toBeOnTheScreen();
});
