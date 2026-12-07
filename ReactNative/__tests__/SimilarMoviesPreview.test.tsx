import React from 'react';
import {act, render, screen, userEvent} from '@testing-library/react-native';
import {FlatList, NativeModules} from 'react-native';
import SimilarMoviesPreview from '../SimilarMoviesPreview';

const requestID = 'test-request';
const firstMovie = {
  id: 1,
  title: '테스트 영화',
  originalTitle: null,
  posterURL: null,
};
const nextMovie = {
  id: 2,
  title: '다음 페이지 영화',
  originalTitle: null,
  posterURL: null,
};
const nextPage = {
  status: 'loaded',
  movies: [nextMovie],
  page: 2,
  hasMore: false,
};

beforeEach(() => {
  NativeModules.SimilarMoviesNavigation = {
    loadNextPage: jest.fn(),
    reportFirstRowLayout: jest.fn(),
    selectMovie: jest.fn(),
  };
});

afterEach(() => {
  delete NativeModules.SimilarMoviesNavigation;
  jest.restoreAllMocks();
});

async function renderPreview(hasMore: boolean) {
  const renderList = jest.spyOn(FlatList.prototype, 'render');
  await render(
    <SimilarMoviesPreview
      movies={[firstMovie]}
      page={1}
      totalPages={hasMore ? 2 : 1}
      hasMore={hasMore}
      requestID={requestID}
    />,
  );

  async function reachListEnd() {
    // Jest has no native scroll layout to trigger FlatList's end callback.
    const list: FlatList<typeof firstMovie> = renderList.mock.contexts[0];
    await act(() => {
      list.props.onEndReached!({distanceFromEnd: 0});
    });
  }

  return {reachListEnd};
}

test('renders the title of a movie passed from iOS', async () => {
  await renderPreview(false);

  expect(screen.getByText('비슷한 작품')).toBeOnTheScreen();
  expect(screen.getByText(firstMovie.title)).toBeOnTheScreen();
});

test('requests the next page at the list end and appends the new movie', async () => {
  const {loadNextPage} = NativeModules.SimilarMoviesNavigation;
  loadNextPage.mockResolvedValueOnce(nextPage);
  const {reachListEnd} = await renderPreview(true);

  await reachListEnd();

  expect(loadNextPage).toHaveBeenCalledTimes(1);
  expect(loadNextPage).toHaveBeenCalledWith(requestID);
  const [firstRow, nextRow] = screen.getAllByRole('button');
  expect(firstRow).toHaveTextContent(firstMovie.title);
  expect(nextRow).toHaveTextContent(nextMovie.title);
});

test('keeps the current list on failure and appends the new movie after retrying', async () => {
  const user = userEvent.setup();
  const {loadNextPage} = NativeModules.SimilarMoviesNavigation;
  loadNextPage
    .mockResolvedValueOnce({status: 'failed', hasMore: true})
    .mockResolvedValueOnce(nextPage);
  const {reachListEnd} = await renderPreview(true);

  await reachListEnd();

  const retryButton = screen.getByRole('button', {name: '다시 시도'});
  expect(screen.getByText(firstMovie.title)).toBeOnTheScreen();
  expect(screen.getByText('작품을 더 불러오지 못했어요.')).toBeOnTheScreen();
  expect(screen.queryByText(nextMovie.title)).toBeNull();

  await user.press(retryButton);

  expect(loadNextPage).toHaveBeenCalledTimes(2);
  expect(loadNextPage).toHaveBeenNthCalledWith(2, requestID);
  expect(screen.getByText(firstMovie.title)).toBeOnTheScreen();
  expect(screen.getByText(nextMovie.title)).toBeOnTheScreen();
  expect(screen.queryByRole('button', {name: '다시 시도'})).toBeNull();
});

test('passes the selected movie ID and current request ID to iOS', async () => {
  const user = userEvent.setup();
  const {loadNextPage, selectMovie} = NativeModules.SimilarMoviesNavigation;
  loadNextPage.mockResolvedValueOnce(nextPage);
  const {reachListEnd} = await renderPreview(true);
  await reachListEnd();

  await user.press(screen.getByRole('button', {name: nextMovie.title}));

  expect(selectMovie).toHaveBeenCalledTimes(1);
  expect(selectMovie).toHaveBeenCalledWith(String(nextMovie.id), requestID);
});
