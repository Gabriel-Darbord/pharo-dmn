"
I compare the results of this library with those of the other engines, which the kit keeps in its folder `TestResults`. I write the tables of the documentation.

	comparison := DMNKitComparison in: '/tmp/tck/TestResults' asFileReference.
	comparison table.
	comparison casesThatMostFail.

Instance Variables
	kit: a DMNKit
	reports: the DMNKitReport of each engine that gives its cases, and ours at the end
"
Class {
	#name : 'DMNKitComparison',
	#superclass : 'Object',
	#instVars : [
		'kit',
		'reports'
	],
	#category : 'DMN-Tests-Kit',
	#package : 'DMN-Tests',
	#tag : 'Kit'
}

{ #category : 'instance creation' }
DMNKitComparison class >> in: aDirectory [

	^ self new
		  setDirectory: aDirectory;
		  yourself
]

{ #category : 'accessing' }
DMNKitComparison >> casesThatMostFail [
	"Answer the paths of the cases that more than half of the other engines run and do not pass."

	| others |
	others := reports allButLast.
	^ kit compliantCases
		  select: [ :each |
		  (others count: [ :report | (report statusOf: each) isNotNil and: [ (report passes: each) not ] ]) * 2 > others size ]
		  thenCollect: [ :each | each path ]
]

{ #category : 'accessing' }
DMNKitComparison >> enginesThatPass: aCase [

	^ reports select: [ :each | each passes: aCase ] thenCollect: [ :each | each name ]
]

{ #category : 'accessing' }
DMNKitComparison >> reports [

	^ reports
]

{ #category : 'reporting' }
DMNKitComparison >> rowOf: aReport [

	| cases passed told |
	cases := kit compliantCases.
	passed := cases count: [ :each | aReport passes: each ].
	told := cases count: [ :each | (aReport statusOf: each) isNotNil ].
	^ '| {1} | {2} | {3} | {4} | {5} |' format: {
			  aReport title.
			  aReport date.
			  passed.
			  (told - passed).
			  (cases size - told) }
]

{ #category : 'initialization' }
DMNKitComparison >> setDirectory: aDirectory [
	"Some engines sent the number of their results only, before the kit asked for each case."

	kit := DMNKit new.
	reports := aDirectory allFiles
		           select: [ :each | each basename = 'tck_results.csv' ]
		           thenCollect: [ :each | DMNKitReport in: each parent ].
	reports := ((reports select: [ :each | each hasCases ]) sorted: [ :each | each name asLowercase ] ascending) asOrderedCollection.
	reports add: (DMNKitReport of: kit)
]

{ #category : 'reporting' }
DMNKitComparison >> table [
	"Answer a table in Markdown, over the cases of the levels 2 and 3."

	^ String streamContents: [ :stream |
			  stream
				  << '| Engine | Results of | Passed | Not passed | Not in its results |';
				  lf.
			  stream
				  << '| --- | --- | --- | --- | --- |';
				  lf.
			  reports do: [ :each |
					  stream
						  << (self rowOf: each);
						  lf ] ]
]
