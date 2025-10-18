<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/html">
<head>
    <title>J'adore les plantes</title>
    <meta charset="utf-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=0.6">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/skeleton/2.0.4/skeleton.min.css"
          integrity="sha512-EZLkOqwILORob+p0BXZc+Vm3RgJBOe1Iq/0fiI7r/wJgzOFZMlsqTa29UEl6v6U6gsV4uIpsNZoV32YZqrCRCQ=="
          crossorigin="anonymous" referrerpolicy="no-referrer"/>
    <link href='//fonts.googleapis.com/css?family=Raleway:400,300,600' rel='stylesheet' type='text/css'>
    <style>
      input[type="time"] {
        height: 38px;
          padding: 6px 10px;
          background-color: #fff;
          border: 1px solid #D1D1D1;
          border-radius: 4px;
          box-shadow: none;
          box-sizing: border-box;
          font-family:Raleway;
      }

      datalist {
          display: flex;
          flex-direction: column;
          justify-content: space-between;
          writing-mode: vertical-lr;
          width: 100%;
        }

        option {
          padding: 0;
        }

        input[type="range"] {
          width: 100%;
          margin: 0;
        }





    </style>
</head>
<body>

<div class="container">
    <div style="text-align:center">
        <img src="https://d1nhio0ox7pgb.cloudfront.net/_img/g_collection_png/standard/128x128/plant.png"
             class="u-max-full-width">
    </div>

    <hr style="border: 1px solid #afafaf">

    <div class="row">
        <div class="one-half column" style="margin-top:3rem">
            <h3 class="section-heading">Watering interface</h3>
            % if watering['is_on']:
            <h5 style="color: #196f3d; margin:0">ON</h5>
            % else:
            <h5 style="color: #c0392b; margin:0 ">OFF</h5>
            % end
        </div>

        <div class="one-half column ">
            <img src="https://www.iconexperience.com/_img/g_collection_png/standard/128x128/drop.png"
                 class="u-pull-right u-max-full-width">
        </div>
    </div>

    <hr>
    % include('watering.tpl', base_url='/watering', **watering)

    <hr style="border: 1px solid #afafaf">

    <div class="row">
        <div class="one-half column" style="margin-top:3rem">
            <h3 class="section-heading">Lighting interface</h3>
            <h5 style="margin:0">
                % if lighting['is_on']:
                <span style="color: #196f3d;">ON</span>
                % else:
                <span style="color: #c0392b;">OFF</span>
                % end
                <small> Mode
                % if lighting['is_automatic']:
                Automatique
                % else:
                Manuel
                % end
                </small>
            </h5>

        </div>

        <div class="one-half column ">
            <img src="https://www.iconexperience.com/_img/g_collection_png/standard/128x128/lightbulb_on.png"
                 class="u-pull-right u-max-full-width">
        </div>
    </div>

    <hr>
    % include('light.tpl', base_url='/lighting',**lighting)
    <hr style="border: 1px solid #afafaf">

    <div class="row">
        <div class="one-half column" style="margin-top:5rem">
            <h3 class="section-heading">Logging interface</h3>
        </div>

        <div class="one-half column ">
            <img src="https://www.iconexperience.com/_img/g_collection_png/standard/128x128/history2.png"
                 class="u-pull-right u-max-full-width">
        </div>
    </div>

    <hr>

    <table class="u-full-width">
        <thead>
        <tr>
            <th>Date</th>
            <th>Heure</th>
            <th>Source</th>
            <th>Interface</th>
            <th>Status</th>
        </tr>
        </thead>
        <tbody>
        % for date, source, interface, status in logs:
        <tr>
            <td>{{date.date()}}</td>
            <td>{{date.strftime("%Hh%M %Ss")}}</td>
            <td>{{source}}</td>
            <td>{{interface}}</td>
            <td>{{status}}</td>
        </tr>
        % end

        </tbody>
    </table>

</div>


</body>
</html>

