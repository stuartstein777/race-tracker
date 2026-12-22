module Main exposing (main)

import Browser
import Html exposing (Html, button, div, h1, h2, p, text)
import Html.Attributes exposing (attribute, class)
import Html.Events exposing (onClick)
import Task
import Time


type alias Date =
    { year : Int, month : Int, day : Int }


type alias Model =
    { today : Maybe Date
    , year : Int
    , month : Int
    , zone : Time.Zone
    }


type Msg
    = GotZone Time.Zone
    | Tick Time.Posix
    | ChangeMonth Int
    | GoToToday


main : Program () Model Msg
main =
    Browser.element
        { init = init
        , update = update
        , subscriptions = \_ -> Time.every 60000 Tick
        , view = view
        }


init : () -> ( Model, Cmd Msg )
init _ =
    ( { today = Nothing, year = 2000, month = 1, zone = Time.utc }
    , Task.perform GotZone Time.here
    )


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case msg of
        GotZone zone ->
            ( { model | zone = zone }, Task.perform Tick Time.now )

        Tick instant ->
            let
                date =
                    { year = Time.toYear model.zone instant
                    , month = monthNumber (Time.toMonth model.zone instant)
                    , day = Time.toDay model.zone instant
                    }
            in
            case model.today of
                Nothing ->
                    ( { model | today = Just date, year = date.year, month = date.month }, Cmd.none )

                Just _ ->
                    ( { model | today = Just date }, Cmd.none )

        ChangeMonth offset ->
            let
                index =
                    model.year * 12 + model.month - 1 + offset
            in
            ( { model | year = index // 12, month = modBy 12 index + 1 }, Cmd.none )

        GoToToday ->
            case model.today of
                Just date ->
                    ( { model | year = date.year, month = date.month }, Cmd.none )

                Nothing ->
                    ( model, Cmd.none )


view : Model -> Html Msg
view model =
    div []
        [ h1 [] [ text "Race Tracker" ]
        , case model.today of
            Nothing ->
                p [ class "today" ] [ text "Loading today's date…" ]

            Just date ->
                div []
                    [ p [ class "today" ] [ text ("Today: " ++ monthName date.month ++ " " ++ String.fromInt date.day ++ ", " ++ String.fromInt date.year) ]
                    , div [ class "calendar" ]
                        [ div [ class "navigation" ]
                            [ button [ onClick (ChangeMonth -1), attribute "aria-label" "Previous month" ] [ text "←" ]
                            , h2 [ attribute "aria-live" "polite" ] [ text (monthName model.month ++ " " ++ String.fromInt model.year) ]
                            , button [ onClick GoToToday ] [ text "Today" ]
                            , button [ onClick (ChangeMonth 1), attribute "aria-label" "Next month" ] [ text "→" ]
                            ]
                        , div [ class "grid" ]
                            (List.map (\day -> div [ class "weekday" ] [ text day ]) [ "Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat" ]
                                ++ List.repeat (firstWeekday model.year model.month) (div [ class "empty", attribute "aria-hidden" "true" ] [])
                                ++ List.map (viewDay model date) (List.range 1 (daysInMonth model.year model.month))
                            )
                        ]
                    ]
        ]


viewDay : Model -> Date -> Int -> Html Msg
viewDay model today day =
    if model.year == today.year && model.month == today.month && day == today.day then
        div [ class "day current", attribute "aria-current" "date" ] [ text (String.fromInt day) ]

    else
        div [ class "day" ] [ text (String.fromInt day) ]


daysInMonth : Int -> Int -> Int
daysInMonth year month =
    case month of
        2 ->
            if modBy 400 year == 0 || (modBy 4 year == 0 && modBy 100 year /= 0) then
                29

            else
                28

        4 ->
            30

        6 ->
            30

        9 ->
            30

        11 ->
            30

        _ ->
            31


firstWeekday : Int -> Int -> Int
firstWeekday year month =
    let
        y =
            if month < 3 then
                year - 1

            else
                year

        offset =
            List.drop (month - 1) [ 0, 3, 2, 5, 0, 3, 5, 1, 4, 6, 2, 4 ] |> List.head |> Maybe.withDefault 0
    in
    modBy 7 (y + y // 4 - y // 100 + y // 400 + offset + 1)


monthNumber : Time.Month -> Int
monthNumber month =
    case month of
        Time.Jan ->
            1

        Time.Feb ->
            2

        Time.Mar ->
            3

        Time.Apr ->
            4

        Time.May ->
            5

        Time.Jun ->
            6

        Time.Jul ->
            7

        Time.Aug ->
            8

        Time.Sep ->
            9

        Time.Oct ->
            10

        Time.Nov ->
            11

        Time.Dec ->
            12


monthName : Int -> String
monthName month =
    List.drop (month - 1) [ "January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December" ]
        |> List.head
        |> Maybe.withDefault ""
