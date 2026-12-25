"
I find the files of the repository that are no code, such as the official tests.

	DMNRepository directory / 'tck'
"
Class {
	#name : 'DMNRepository',
	#superclass : 'Object',
	#category : 'DMN-Tests-Kit',
	#package : 'DMN-Tests',
	#tag : 'Kit'
}

{ #category : 'accessing' }
DMNRepository class >> directory [
	"Loading keeps only the packages, so I look for the directory they come from: the clone when Iceberg has one, else the directory that Metacello loaded."

	| registration description |
	(IceRepository registeredRepositoryIncludingPackage: self package) ifNotNil: [ :repository |
		repository location ifNotNil: [ :directory | ^ directory asFileReference ] ].
	registration := MetacelloProjectRegistration
		                registrationForClassNamed: 'BaselineOfDMN'
		                ifAbsent: [ ^ self error: 'DMN was not loaded with its baseline: where is its repository?' ].
	description := registration repositoryDescriptions first.
	(#( 'tonel' 'filetree' ) includes: (description copyUpTo: $:)) ifFalse: [ ^ self error: 'No directory in ' , description ].
	^ ((description copyAfter: $:) withoutPrefix: '//') asFileReference parent
]
