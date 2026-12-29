--------------------------------------------------------------------
--
-- EncodeDecode.elm
-- Copyright (c) 2026 Bill St. Clair <billstclair@gmail.com>
-- Some rights reserved.
-- Distributed under the MIT License
-- See LICENSE
--
-------------------------------------------------------------------------------


module ElmCrop.EncodeDecode exposing
    ( ImgSize
    , Pair
    , SavedModel
    , WindowSize
    , decodeImgSize
    , decodeSavedModel
    , elementDecoder
    , encodeElement
    , encodeImgSize
    , encodeMaybe
    , encodePair
    , encodeSavedModel
    , encodeViewport
    , encodeViewportScene
    , imgSizeDecoder
    , pairDecoder
    , savedModelDecoder
    , viewportDecoder
    , viewportSceneDecoder
    , windowSizeDecoder
    , windowSizeEncoder
    )

import Browser.Dom exposing (Element, Viewport)
import Dict exposing (Dict)
import Json.Decode as JD exposing (Decoder)
import Json.Decode.Pipeline as DP exposing (custom, hardcoded, optional, required)
import Json.Encode as JE exposing (Value)


type alias Pair =
    { width : Float
    , height : Float
    }


encodePair : Pair -> Value
encodePair pair =
    JE.object
        [ ( "width", JE.float pair.width )
        , ( "height", JE.float pair.height )
        ]


pairDecoder : Decoder Pair
pairDecoder =
    JD.succeed Pair
        |> required "width" JD.float
        |> required "height" JD.float


encodeMaybe : (x -> Value) -> Maybe x -> Value
encodeMaybe encoder maybeX =
    case maybeX of
        Nothing ->
            JE.null

        Just x ->
            encoder x


type alias WindowSize =
    ( Int, Int )


{-| Must be `comparable` for `udpate` to write to `LocalStorage` only when necessary.
-}
type alias SavedModel =
    { windowSize : Maybe WindowSize
    , divViewports : Dict String Viewport
    , divElements : Dict String Element
    , imgSizes : Dict String ImgSize
    }


encodeSavedModel : SavedModel -> Value
encodeSavedModel savedModel =
    JE.object
        [ ( "windowSize", encodeMaybe windowSizeEncoder savedModel.windowSize )
        , ( "divViewports", JE.dict identity encodeViewport savedModel.divViewports )
        , ( "divElements", JE.dict identity encodeElement savedModel.divElements )
        , ( "imgSizes", JE.dict identity encodeImgSize savedModel.imgSizes )
        ]


savedModelDecoder : Decoder SavedModel
savedModelDecoder =
    JD.succeed SavedModel
        |> optional "windowSize" (JD.nullable windowSizeDecoder) Nothing
        |> optional "divViewports" (JD.dict viewportDecoder) Dict.empty
        |> optional "divElements" (JD.dict elementDecoder) Dict.empty
        |> optional "imgSizes" (JD.dict imgSizeDecoder) Dict.empty


decodeSavedModel : Value -> Result JD.Error SavedModel
decodeSavedModel value =
    JD.decodeValue savedModelDecoder value


windowSizeEncoder : WindowSize -> Value
windowSizeEncoder ( width, height ) =
    JE.object
        [ ( "w", JE.int width )
        , ( "h", JE.int height )
        ]


type alias WindowSizeRecord =
    { w : Int
    , h : Int
    }


windowSizeDecoder : Decoder WindowSize
windowSizeDecoder =
    (JD.succeed WindowSizeRecord
        |> required "w" JD.int
        |> required "h" JD.int
    )
        |> JD.andThen
            (\rec ->
                JD.succeed ( rec.w, rec.h )
            )


type alias ViewportScene =
    { width : Float
    , height : Float
    }


encodeViewportScene : ViewportScene -> Value
encodeViewportScene scene =
    JE.object
        [ ( "width", JE.float scene.width )
        , ( "height", JE.float scene.height )
        ]


viewportSceneDecoder : Decoder ViewportScene
viewportSceneDecoder =
    JD.succeed ViewportScene
        |> required "width" JD.float
        |> required "height" JD.float


type alias ViewportViewport =
    { x : Float
    , y : Float
    , width : Float
    , height : Float
    }


encodeElement : Element -> Value
encodeElement element =
    JE.object
        [ ( "scene", encodeScene element.scene )
        , ( "viewport", encodeElementViewport element.viewport )
        , ( "element", encodeElementElement element.element )
        ]


elementDecoder : Decoder Element
elementDecoder =
    JD.succeed Element
        |> required "scene" sceneDecoder
        |> required "viewport" elementViewportDecoder
        |> required "element" elementElementDecoder


type alias ElementViewport =
    { x : Float
    , y : Float
    , width : Float
    , height : Float
    }


encodeElementViewport : ElementViewport -> Value
encodeElementViewport ev =
    JE.object
        [ ( "x", JE.float ev.x )
        , ( "y", JE.float ev.y )
        , ( "width", JE.float ev.width )
        , ( "height", JE.float ev.height )
        ]


elementViewportDecoder : Decoder ElementViewport
elementViewportDecoder =
    JD.succeed ElementViewport
        |> required "x" JD.float
        |> required "y" JD.float
        |> required "width" JD.float
        |> required "height" JD.float


type alias Scene =
    { width : Float
    , height : Float
    }


encodeScene : Scene -> Value
encodeScene scene =
    JE.object
        [ ( "width", JE.float scene.width )
        , ( "height", JE.float scene.height )
        ]


sceneDecoder : Decoder Scene
sceneDecoder =
    JD.succeed Scene
        |> required "width" JD.float
        |> required "height" JD.float


type alias ElementElement =
    { x : Float
    , y : Float
    , width : Float
    , height : Float
    }


encodeElementElement : ElementElement -> Value
encodeElementElement ee =
    JE.object
        [ ( "x", JE.float ee.x )
        , ( "y", JE.float ee.y )
        , ( "width", JE.float ee.width )
        , ( "height", JE.float ee.height )
        ]


elementElementDecoder : Decoder ElementElement
elementElementDecoder =
    JD.succeed ElementElement
        |> required "x" JD.float
        |> required "y" JD.float
        |> required "width" JD.float
        |> required "height" JD.float


encodeViewportViewport : ViewportViewport -> Value
encodeViewportViewport vpvp =
    JE.object
        [ ( "x", JE.float vpvp.x )
        , ( "y", JE.float vpvp.y )
        , ( "width", JE.float vpvp.width )
        , ( "height", JE.float vpvp.height )
        ]


viewportViewportDecoder : Decoder ViewportViewport
viewportViewportDecoder =
    JD.succeed ViewportViewport
        |> required "x" JD.float
        |> required "y" JD.float
        |> required "width" JD.float
        |> required "height" JD.float


encodeViewport : Viewport -> Value
encodeViewport viewport =
    JE.object
        [ ( "scene", encodeViewportScene viewport.scene )
        , ( "viewport", encodeViewportViewport viewport.viewport )
        ]


viewportDecoder : Decoder Viewport
viewportDecoder =
    JD.succeed Viewport
        |> required "scene" viewportSceneDecoder
        |> required "viewport" viewportViewportDecoder


type alias ImgSize =
    { id : String
    , width : Int
    , naturalWidth : Int
    , height : Int
    , naturalHeight : Int
    }


encodeImgSize : ImgSize -> Value
encodeImgSize imgSize =
    JE.object
        [ ( "id", JE.string imgSize.id )
        , ( "width", JE.int imgSize.width )
        , ( "naturalWidth", JE.int imgSize.naturalWidth )
        , ( "height", JE.int imgSize.height )
        , ( "naturalHeight", JE.int imgSize.naturalHeight )
        ]


imgSizeDecoder : Decoder ImgSize
imgSizeDecoder =
    JD.succeed ImgSize
        |> required "id" JD.string
        |> required "width" JD.int
        |> required "naturalWidth" JD.int
        |> required "height" JD.int
        |> required "naturalHeight" JD.int


decodeImgSize : Value -> Result JD.Error ImgSize
decodeImgSize value =
    JD.decodeValue imgSizeDecoder value
