import React, {useState} from 'react';
import {Pressable, ScrollView, StyleSheet, Text, View} from 'react-native';

type SortOrder = 'original' | 'releaseDate' | 'rating';

type Props = {
  sortOrder: SortOrder;
  ratedSevenOrHigher: boolean;
};

type Option<Value> = {
  value: Value;
  label: string;
};

const sortOptions: Option<SortOrder>[] = [
  {value: 'original', label: '기본순'},
  {value: 'releaseDate', label: '최신순'},
  {value: 'rating', label: '평점순'},
];

const ratingOptions: Option<boolean>[] = [
  {value: false, label: '전체'},
  {value: true, label: '평점 7 이상'},
];

export default function MovieFiltersEditor({
  sortOrder: initialSortOrder,
  ratedSevenOrHigher: initialRatedSevenOrHigher,
}: Props) {
  const [sortOrder, setSortOrder] = useState(initialSortOrder);
  const [ratedSevenOrHigher, setRatedSevenOrHigher] = useState(
    initialRatedSevenOrHigher,
  );

  return (
    <ScrollView
      style={styles.container}
      contentContainerStyle={styles.content}
      contentInsetAdjustmentBehavior="automatic">
      <Text accessibilityRole="header" style={styles.title}>
        정렬·필터
      </Text>
      <FilterOptions
        title="정렬"
        options={sortOptions}
        selection={sortOrder}
        onSelect={setSortOrder}
      />
      <FilterOptions
        title="평점"
        options={ratingOptions}
        selection={ratedSevenOrHigher}
        onSelect={setRatedSevenOrHigher}
      />
    </ScrollView>
  );
}

function FilterOptions<Value extends string | boolean>({
  title,
  options,
  selection,
  onSelect,
}: {
  title: string;
  options: Option<Value>[];
  selection: Value;
  onSelect: (value: Value) => void;
}) {
  return (
    <View style={styles.group}>
      <Text accessibilityRole="header" style={styles.heading}>
        {title}
      </Text>
      {options.map(({value, label}) => {
        const isSelected = value === selection;
        return (
          <Pressable
            key={String(value)}
            accessibilityRole="radio"
            accessibilityLabel={label}
            accessibilityState={{checked: isSelected}}
            onPress={() => onSelect(value)}
            style={[styles.option, isSelected && styles.selectedOption]}>
            <Text style={styles.optionLabel}>{label}</Text>
            {isSelected ? <Text style={styles.optionLabel}>✓</Text> : null}
          </Pressable>
        );
      })}
    </View>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: '#161616',
  },
  content: {
    padding: 20,
    gap: 24,
  },
  title: {
    color: '#ffffff',
    fontSize: 22,
    fontWeight: '700',
  },
  group: {
    gap: 8,
  },
  heading: {
    color: '#aaaaaa',
    fontSize: 15,
    fontWeight: '600',
  },
  option: {
    minHeight: 48,
    paddingHorizontal: 14,
    paddingVertical: 10,
    borderRadius: 8,
    backgroundColor: '#242424',
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    gap: 8,
  },
  selectedOption: {
    backgroundColor: '#393939',
  },
  optionLabel: {
    color: '#ffffff',
    fontSize: 16,
  },
});
